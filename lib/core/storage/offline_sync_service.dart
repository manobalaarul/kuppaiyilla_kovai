import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../network/api_endpoints.dart';
import '../network/api_service.dart';
import '../network/failure.dart';

class SyncSummary {
  final int totalPending;
  final int totalSuccess;
  final int totalFailed;
  final int wasteReceiptsCount;
  final int cscCount;
  final int hotspotCount;
  final int doorToDoorCount;

  const SyncSummary({
    this.totalPending = 0,
    this.totalSuccess = 0,
    this.totalFailed = 0,
    this.wasteReceiptsCount = 0,
    this.cscCount = 0,
    this.hotspotCount = 0,
    this.doorToDoorCount = 0,
  });
}

class OfflineSyncService {
  static const String boxName = 'offline_sync_box';
  static const String keyWasteReceipts = 'offline_waste_receipts';
  static const String keyCsc = 'offline_csc_inspections';
  static const String keyHotspot = 'offline_hotspot_cleanings';
  static const String keyDoorToDoor = 'offline_door_to_door';
  static const String keyLastSynced = 'last_synced_at';

  final ApiService _apiService;
  Box? _box;

  final ValueNotifier<int> pendingCountNotifier = ValueNotifier<int>(0);
  final ValueNotifier<bool> isSyncingNotifier = ValueNotifier<bool>(false);

  OfflineSyncService({required ApiService apiService})
    : _apiService = apiService;

  Future<void> init() async {
    if (!Hive.isBoxOpen(boxName)) {
      _box = await Hive.openBox(boxName);
    } else {
      _box = Hive.box(boxName);
    }
    _updatePendingCount();
  }

  Box get box {
    if (_box == null || !_box!.isOpen) {
      _box = Hive.box(boxName);
    }
    return _box!;
  }

  void _updatePendingCount() {
    final wr = _getRawList(keyWasteReceipts).length;
    final csc = _getRawList(keyCsc).length;
    final hs = _getRawList(keyHotspot).length;
    final d2d = _getRawList(keyDoorToDoor).length;
    pendingCountNotifier.value = wr + csc + hs + d2d;
  }

  List<Map<String, dynamic>> _getRawList(String key) {
    try {
      final raw = box.get(key);
      if (raw == null) return [];
      if (raw is List) {
        return raw
            .map((item) {
              if (item is Map) {
                return Map<String, dynamic>.from(item);
              }
              if (item is String) {
                return Map<String, dynamic>.from(jsonDecode(item) as Map);
              }
              return <String, dynamic>{};
            })
            .where((e) => e.isNotEmpty)
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> _saveRawList(String key, List<Map<String, dynamic>> list) async {
    await box.put(key, list);
    _updatePendingCount();
  }

  String get lastSyncedAtFormatted {
    final raw = box.get(keyLastSynced);
    if (raw == null) return 'Never';
    try {
      final dt = DateTime.parse(raw.toString()).toLocal();
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} '
          '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return raw.toString();
    }
  }

  int get pendingCount => pendingCountNotifier.value;
  int get pendingWasteReceiptsCount => _getRawList(keyWasteReceipts).length;
  int get pendingCscCount => _getRawList(keyCsc).length;
  int get pendingHotspotsCount => _getRawList(keyHotspot).length;
  int get pendingDoorToDoorCount => _getRawList(keyDoorToDoor).length;

  // -------------------------------------------------------------
  // Queue methods
  // -------------------------------------------------------------
  Future<void> queueWasteReceipt(Map<String, dynamic> data) async {
    final list = _getRawList(keyWasteReceipts);
    final item = Map<String, dynamic>.from(data);
    item['_queued_at'] = DateTime.now().toIso8601String();
    list.add(item);
    await _saveRawList(keyWasteReceipts, list);
  }

  Future<void> queueDoorToDoor(Map<String, dynamic> data) async {
    final list = _getRawList(keyDoorToDoor);
    final item = Map<String, dynamic>.from(data);
    item['_queued_at'] = DateTime.now().toIso8601String();
    list.add(item);
    await _saveRawList(keyDoorToDoor, list);
  }

  Future<void> queueCscInspection({
    required Map<String, String> fields,
    required Map<String, File?> files,
  }) async {
    final list = _getRawList(keyCsc);
    final filePaths = <String, String>{};
    files.forEach((k, v) {
      if (v != null) filePaths[k] = v.path;
    });

    final item = {
      'fields': fields,
      'filePaths': filePaths,
      '_queued_at': DateTime.now().toIso8601String(),
    };
    list.add(item);
    await _saveRawList(keyCsc, list);
  }

  Future<void> queueHotspotCleaning({
    required Map<String, String> fields,
    required List<MapEntry<String, File>> files,
  }) async {
    final list = _getRawList(keyHotspot);
    final fileEntriesJson = files
        .map((e) => {'key': e.key, 'path': e.value.path})
        .toList();

    final item = {
      'fields': fields,
      'files': fileEntriesJson,
      '_queued_at': DateTime.now().toIso8601String(),
    };
    list.add(item);
    await _saveRawList(keyHotspot, list);
  }

  // -------------------------------------------------------------
  // Sync all pending records to server
  // -------------------------------------------------------------
  Future<SyncSummary> syncAllPending() async {
    if (isSyncingNotifier.value) {
      return SyncSummary(totalPending: pendingCount);
    }

    isSyncingNotifier.value = true;
    int successCount = 0;
    int failCount = 0;

    final initialWr = _getRawList(keyWasteReceipts);
    final initialCsc = _getRawList(keyCsc);
    final initialHs = _getRawList(keyHotspot);
    final initialD2d = _getRawList(keyDoorToDoor);

    try {
      // 1. Waste Receipts
      final remainingWr = <Map<String, dynamic>>[];
      for (final item in initialWr) {
        try {
          final payload = Map<String, dynamic>.from(item)..remove('_queued_at');
          final res = await _apiService.post(
            ApiEndpoints.wasteReceipt,
            data: payload,
          );
          if (res.isFailure) {
            failCount++;
            // Only retry if network failure; if rejected by server (validation), discard item
            if (res.failureOrNull is NetworkFailure) {
              remainingWr.add(item);
            }
          } else {
            successCount++;
          }
        } catch (e) {
          failCount++;
          if (e is SocketException ||
              e is TimeoutException ||
              e is NetworkFailure) {
            remainingWr.add(item);
          }
        }
      }
      await _saveRawList(keyWasteReceipts, remainingWr);

      // 2. CSC Inspections
      final remainingCsc = <Map<String, dynamic>>[];
      for (final item in initialCsc) {
        try {
          final fields = Map<String, String>.from(item['fields'] as Map);
          final rawPaths = Map<String, dynamic>.from(
            item['filePaths'] as Map? ?? {},
          );
          final files = <String, File?>{};
          rawPaths.forEach((k, v) {
            final f = File(v.toString());
            if (f.existsSync()) {
              files[k] = f;
            }
          });
          final res = await _apiService.postMultipart(
            ApiEndpoints.cscCreate,
            fields: fields,
            files: files,
          );
          if (res.isFailure) {
            failCount++;
            // Only retry if network failure; if rejected by server (validation), discard item
            if (res.failureOrNull is NetworkFailure) {
              remainingCsc.add(item);
            }
          } else {
            successCount++;
          }
        } catch (e) {
          failCount++;
          if (e is SocketException ||
              e is TimeoutException ||
              e is NetworkFailure) {
            remainingCsc.add(item);
          }
        }
      }
      await _saveRawList(keyCsc, remainingCsc);

      // 3. Hotspot Cleanings
      final remainingHs = <Map<String, dynamic>>[];
      for (final item in initialHs) {
        try {
          final fields = Map<String, String>.from(item['fields'] as Map);
          final rawFiles = (item['files'] as List? ?? []);
          final fileEntries = <MapEntry<String, File>>[];
          for (final fItem in rawFiles) {
            final fMap = Map<String, dynamic>.from(fItem as Map);
            final f = File(fMap['path'].toString());
            if (f.existsSync()) {
              fileEntries.add(MapEntry(fMap['key'].toString(), f));
            }
          }
          final res = await _apiService.postMultipart(
            ApiEndpoints.hotspotCleaningCreate,
            fields: fields,
            fileEntries: fileEntries,
          );
          if (res.isFailure) {
            failCount++;
            // Only retry if network failure; if rejected by server (validation), discard item
            if (res.failureOrNull is NetworkFailure) {
              remainingHs.add(item);
            }
          } else {
            successCount++;
          }
        } catch (e) {
          failCount++;
          if (e is SocketException ||
              e is TimeoutException ||
              e is NetworkFailure) {
            remainingHs.add(item);
          }
        }
      }
      await _saveRawList(keyHotspot, remainingHs);

      // 4. Door to Door Collections
      final remainingD2d = <Map<String, dynamic>>[];
      for (final item in initialD2d) {
        try {
          final payload = Map<String, dynamic>.from(item)..remove('_queued_at');
          final res = await _apiService.post(
            ApiEndpoints.doorToDoorCreate,
            data: payload,
          );
          if (res.isFailure) {
            failCount++;
            if (res.failureOrNull is NetworkFailure) {
              remainingD2d.add(item);
            }
          } else {
            successCount++;
          }
        } catch (e) {
          failCount++;
          if (e is SocketException ||
              e is TimeoutException ||
              e is NetworkFailure) {
            remainingD2d.add(item);
          }
        }
      }
      await _saveRawList(keyDoorToDoor, remainingD2d);

      if (successCount > 0) {
        await box.put(keyLastSynced, DateTime.now().toIso8601String());
      }
    } catch (_) {
      // General failure
    } finally {
      isSyncingNotifier.value = false;
      _updatePendingCount();
    }

    return SyncSummary(
      totalPending: pendingCount,
      totalSuccess: successCount,
      totalFailed: failCount,
      wasteReceiptsCount: _getRawList(keyWasteReceipts).length,
      cscCount: _getRawList(keyCsc).length,
      hotspotCount: _getRawList(keyHotspot).length,
      doorToDoorCount: _getRawList(keyDoorToDoor).length,
    );
  }
}
