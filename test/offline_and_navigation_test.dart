import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mcc_monitoring/core/network/api_service.dart';
import 'package:mcc_monitoring/core/network/failure.dart';
import 'package:mcc_monitoring/core/storage/offline_sync_service.dart';
import 'package:mcc_monitoring/features/csc/data/models/csc_model.dart';
import 'package:mcc_monitoring/features/hotspot_cleaning/data/models/hotspot_cleaning_model.dart';
import 'package:mcc_monitoring/features/waste_receipts/data/models/waste_receipt_model.dart';
import 'package:mcc_monitoring/features/waste_receipts/domain/entities/waste_receipt_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Offline Sync and Queue Tests', () {
    test('SyncSummary calculates stats accurately', () {
      const summary = SyncSummary(
        totalPending: 5,
        totalSuccess: 4,
        totalFailed: 1,
        wasteReceiptsCount: 2,
        cscCount: 2,
        hotspotCount: 1,
      );

      expect(summary.totalPending, 5);
      expect(summary.totalSuccess, 4);
      expect(summary.totalFailed, 1);
      expect(summary.wasteReceiptsCount, 2);
      expect(summary.cscCount, 2);
      expect(summary.hotspotCount, 1);
    });

    test('OfflineSyncService constant keys are valid', () {
      expect(OfflineSyncService.boxName, 'offline_sync_box');
      expect(OfflineSyncService.keyWasteReceipts, 'offline_waste_receipts');
      expect(OfflineSyncService.keyCsc, 'offline_csc_inspections');
      expect(OfflineSyncService.keyHotspot, 'offline_hotspot_cleanings');
      expect(OfflineSyncService.keyDoorToDoor, 'offline_door_to_door');
      expect(OfflineSyncService.keyLastSynced, 'last_synced_at');
    });

    test('WasteReceiptModel json serialization for offline storage', () {
      final receipt = WasteReceiptModel(
        id: 'wr-101',
        wasteType: WasteType.wet,
        districtName: 'Kanchipuram',
        blockName: 'Block A',
        panchayatName: 'Panchayat B',
        unitId: 'unit-1',
        quantityKg: 450.5,
        qualityStatus: 'Good',
        vehicleNumber: 'TN-01-AB-1234',
        remarks: 'Collected from market',
        createdAt: DateTime(2026, 3, 20),
      );

      final json = receipt.toJson();
      expect(json['id'], 'wr-101');
      expect(json['vehicle_number'], 'TN-01-AB-1234');
      expect(json['waste_type'], 'wet');
      expect(json['quantity_kg'], 450.5);

      final restored = WasteReceiptModel.fromJson(json);
      expect(restored.id, receipt.id);
      expect(restored.wasteType, WasteType.wet);
      expect(restored.quantityKg, 450.5);
    });

    test('CscModel json serialization for offline storage', () {
      final csc = CscModel(
        id: 'csc-99',
        cscCode: 'CSC-CHN-001',
        cscName: 'Community Center 1',
        isActive: true,
        workerId: 5,
        inspectionDate: DateTime(2026, 9, 27),
        latitude: '13.0827',
        longitude: '80.2707',
        photoBefore: 'https://example.com/before.jpg',
        photoAfter: 'https://example.com/after.jpg',
        photoComplete: 'https://example.com/complete.jpg',
      );

      final json = csc.toJson();
      expect(json['id'], 'csc-99');
      expect(json['csc_code'], 'CSC-CHN-001');
      expect(json['latitude'], '13.0827');
      expect(json['longitude'], '80.2707');

      final restored = CscModel.fromJson(json);
      expect(restored.id, 'csc-99');
      expect(restored.cscCode, 'CSC-CHN-001');
      expect(restored.latitude, '13.0827');
      expect(restored.longitude, '80.2707');
    });

    test('HotspotCleaningModel json serialization for offline storage', () {
      final hotspot = HotspotCleaningModel(
        id: 'hs-88',
        districtCode: 'DIS01',
        blockCode: 'BLK02',
        panchayatCode: 'PAN03',
        hotspotId: 7,
        hotspotCode: 'HS-007',
        hotspotCleaned: 'YES',
        cleaningDate: '27-09-2026',
        cleanedBy: 3,
        status: 'completed',
        remarks: 'Cleaned and sanitized',
        teamMembers: 4,
        beforePhotos: const ['path1.jpg'],
        duringPhotos: const ['path2.jpg'],
        afterPhotos: const ['path3.jpg'],
      );

      final json = hotspot.toJson();
      expect(json['id'], 'hs-88');
      expect(json['district_code'], 'DIS01');
      expect(json['team_members'], 4);
      expect(json['status'], 'completed');

      final restored = HotspotCleaningModel.fromJson(json);
      expect(restored.id, 'hs-88');
      expect(restored.hotspotCode, 'HS-007');
      expect(restored.teamMembers, 4);
      expect(restored.hotspotCleaned, 'YES');
    });

    test(
      'HttpApiService treats success: false as ValidationFailure on 200 OK',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final fakeClient = _FakeHttpClient((request) async {
          return http.Response(
            '{"success":false,"message":"The csc code has already been taken."}',
            200,
            headers: {'content-type': 'application/json'},
          );
        });

        final api = HttpApiService(
          client: fakeClient,
          sharedPreferences: prefs,
        );
        final res = await api.post(
          '/api/csc/create',
          data: {'csc_code': 'CSC001'},
        );

        expect(res.isFailure, true);
        expect(res.failureOrNull, isA<ValidationFailure>());
        expect(
          res.failureOrNull?.message,
          'The csc code has already been taken.',
        );
        // Crucial: Must NOT be NetworkFailure so it is not saved offline
        expect(res.failureOrNull is NetworkFailure, false);
      },
    );

    test(
      'HttpApiService treats 422 with message as ValidationFailure',
      () async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        final fakeClient = _FakeHttpClient((request) async {
          return http.Response(
            '{"success":false,"message":"The csc code has already been taken."}',
            422,
            headers: {'content-type': 'application/json'},
          );
        });

        final api = HttpApiService(
          client: fakeClient,
          sharedPreferences: prefs,
        );
        final res = await api.post(
          '/api/csc/create',
          data: {'csc_code': 'CSC001'},
        );

        expect(res.isFailure, true);
        expect(res.failureOrNull, isA<ValidationFailure>());
        expect(
          res.failureOrNull?.message,
          'The csc code has already been taken.',
        );
        expect(res.failureOrNull is NetworkFailure, false);
      },
    );
  });
}

class _FakeHttpClient extends http.BaseClient {
  final Future<http.Response> Function(http.BaseRequest request) handler;
  _FakeHttpClient(this.handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await handler(request);
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
    );
  }
}
