import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../../../core/storage/offline_sync_service.dart';
import '../../domain/entities/waste_receipt_entity.dart';
import '../models/waste_receipt_model.dart';

abstract class WasteReceiptDataSource {
  Future<List<WasteReceiptModel>> getReceipts({WasteType? type});
  Future<WasteReceiptModel> addReceipt(WasteReceiptModel receipt);
  Future<void> deleteReceipt(String id);
}

class WasteReceiptDataSourceImpl implements WasteReceiptDataSource {
  final ApiService apiService;
  final SharedPreferences sharedPreferences;
  final OfflineSyncService? offlineSyncService;

  static const String _receiptsKey = 'mcc_waste_receipts_cache';

  WasteReceiptDataSourceImpl({
    required this.apiService,
    required this.sharedPreferences,
    this.offlineSyncService,
  });

  @override
  Future<List<WasteReceiptModel>> getReceipts({WasteType? type}) async {
    // 1. Try fetching from live API
    try {
      final res = await apiService.get(ApiEndpoints.wasteReceipt);
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final data = body['data'];
        List rawList = [];

        if (data is Map<String, dynamic> && data['items'] is List) {
          rawList = data['items'] as List;
        } else if (data is List) {
          rawList = data;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final items = rawList
            .map((e) => WasteReceiptModel.fromJson(e as Map<String, dynamic>))
            .toList();

        // Update local cache
        await _saveReceipts(items);

        if (type != null) {
          return items.where((r) => r.wasteType == type).toList();
        }
        return items;
      }
    } catch (_) {
      // Offline fallback below
    }

    // 2. Fallback to cached items when offline
    final cached = sharedPreferences.getString(_receiptsKey);
    List<WasteReceiptModel> all = [];
    if (cached != null) {
      try {
        final List list = jsonDecode(cached);
        all = list
            .map((e) => WasteReceiptModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        all = [];
      }
    }

    if (type != null) {
      return all.where((r) => r.wasteType == type).toList();
    }
    return all;
  }

  @override
  Future<WasteReceiptModel> addReceipt(WasteReceiptModel receipt) async {
    final payload = receipt.toApiPayload();

    try {
      final result = await apiService.post(
        ApiEndpoints.wasteReceipt,
        data: payload,
      );

      if (result is Success<Map<String, dynamic>>) {
        final resMap = result.data;
        if (resMap['success'] == false ||
            resMap['status'] == false ||
            resMap['status'] == 'error' ||
            resMap['status'] == 'failed') {
          final msg = resMap['message']?.toString() ??
              resMap['error']?.toString() ??
              'Validation error';
          throw ValidationFailure(msg);
        }

        final dataMap = resMap['data'] is Map<String, dynamic>
            ? resMap['data'] as Map<String, dynamic>
            : resMap;

        final serverReceipt = WasteReceiptModel.fromJson({
          ...receipt.toJson(),
          ...dataMap,
        });

        final currentList = await _getLocalReceipts();
        final updated = [
          serverReceipt,
          ...currentList.where((r) => r.id != serverReceipt.id),
        ];
        await _saveReceipts(updated);
        return serverReceipt;
      } else if (result is FailureResult<Map<String, dynamic>>) {
        throw result.failure;
      }
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure(e.toString());
    }

    throw const ServerFailure('Failed to submit waste receipt');
  }

  @override
  Future<void> deleteReceipt(String id) async {
    final currentList = await _getLocalReceipts();
    final updated = currentList.where((r) => r.id != id).toList();
    await _saveReceipts(updated);
  }

  Future<List<WasteReceiptModel>> _getLocalReceipts() async {
    final cached = sharedPreferences.getString(_receiptsKey);
    if (cached != null) {
      try {
        final List list = jsonDecode(cached);
        return list
            .map((e) => WasteReceiptModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
    return [];
  }

  Future<void> _saveReceipts(List<WasteReceiptModel> list) async {
    final jsonList = list.map((e) => e.toJson()).toList();
    await sharedPreferences.setString(_receiptsKey, jsonEncode(jsonList));
  }
}
