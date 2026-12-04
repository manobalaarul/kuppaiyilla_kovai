import 'package:flutter_test/flutter_test.dart';
import 'package:mcc_monitoring/features/config/data/models/config_model.dart';
import 'package:mcc_monitoring/features/csc/data/models/csc_model.dart';
import 'package:mcc_monitoring/features/hotspot_cleaning/data/models/hotspot_cleaning_model.dart';

void main() {
  group('CSC and Hotspot Config Master Tests', () {
    test('ConfigCscUnit parses from JSON correctly', () {
      final json = {
        'id': 101,
        'csc_code': 'CSC001',
        'csc_name': 'Gandhi Nagar CSC',
        'district_code': 'TN09',
        'block_code': 'BLK0901',
        'latitude': '12.9716',
        'longitude': '77.5946',
      };

      final unit = ConfigCscUnit.fromJson(json);
      expect(unit.id, 101);
      expect(unit.cscCode, 'CSC001');
      expect(unit.cscName, 'Gandhi Nagar CSC');
      expect(unit.districtCode, 'TN09');
      expect(unit.displayName, 'CSC001 - Gandhi Nagar CSC');
      expect(unit.toJson()['csc_code'], 'CSC001');
    });

    test('ConfigWorker parses from JSON correctly', () {
      final json = {
        'id': 10,
        'worker_name': 'Murugan K',
        'phone_number': '9876543210',
        'address': 'Ward 5, Kattankulathur',
      };

      final worker = ConfigWorker.fromJson(json);
      expect(worker.id, 10);
      expect(worker.workerName, 'Murugan K');
      expect(worker.phoneNumber, '9876543210');
      expect(worker.displayName, 'Murugan K (9876543210)');
      expect(worker.toJson()['worker_name'], 'Murugan K');
    });

    test('ConfigHotspot parses from JSON correctly', () {
      final json = {
        'id': 22,
        'hotspot_code': 'HSP015',
        'panchayat_code': 'PNC090102',
        'block_code': 'BLK0901',
        'district_code': 'TN09',
        'street_name': 'Main Market Road',
        'is_active': true,
      };

      final hotspot = ConfigHotspot.fromJson(json);
      expect(hotspot.id, 22);
      expect(hotspot.hotspotCode, 'HSP015');
      expect(hotspot.streetName, 'Main Market Road');
      expect(hotspot.displayName, 'HSP015 - Main Market Road');
      expect(hotspot.isActive, true);
    });

    test('ConfigUser parses from JSON correctly', () {
      final json = {
        'id': 3,
        'name': 'BALAKRISHNAN',
        'username': 'bdo_bala',
        'mobile': '77777777777777',
        'email': 'balakalam98@gmail.com',
        'status': 'active',
      };

      final user = ConfigUser.fromJson(json);
      expect(user.id, 3);
      expect(user.name, 'BALAKRISHNAN');
      expect(user.username, 'bdo_bala');
      expect(user.mobile, '77777777777777');
      expect(user.displayName, 'BALAKRISHNAN (bdo_bala)');
      expect(user.toJson()['username'], 'bdo_bala');
    });

    test('AppConfigModel parses csc_units, workers, hotspots, and users', () {
      final rawConfig = {
        'success': true,
        'data': {
          'name': 'PB Twins Digitech',
          'version': '1.0.0',
          'env': 'production',
          'master_districts': [
            {
              'district_code': 'TN09',
              'translations': {
                'en': {'name': 'Kanchipuram'},
                'ta': {'name': 'காஞ்சிபுரம்'},
              },
              'is_active': true,
            },
          ],
          'csc_units': [
            {
              'id': 1,
              'csc_code': 'CSC01',
              'csc_name': 'Central CSC',
              'district_code': 'TN09',
            },
          ],
          'workers': [
            {'id': 10, 'worker_name': 'Ramesh S', 'phone_number': '9840012345'},
          ],
          'hotspots': [
            {
              'id': 22,
              'hotspot_code': 'HSP015',
              'district_code': 'TN09',
              'block_code': 'BLK0901',
              'panchayat_code': 'PNC090102',
              'street_name': 'North Cross St',
            },
          ],
          'users': [
            {
              'id': 3,
              'name': 'BALAKRISHNAN',
              'username': 'bdo_bala',
              'mobile': '77777777777777',
              'email': 'balakalam98@gmail.com',
            },
          ],
        },
      };

      final config = AppConfigModel.fromJson(rawConfig);
      expect(config.cscUnits.length, 1);
      expect(config.cscUnits.first.cscCode, 'CSC01');
      expect(config.workers.length, 1);
      expect(config.workers.first.workerName, 'Ramesh S');
      expect(config.hotspots.length, 1);
      expect(config.hotspots.first.hotspotCode, 'HSP015');
      expect(config.users.length, 1);
      expect(config.users.first.name, 'BALAKRISHNAN');
      expect(config.users.first.username, 'bdo_bala');
    });

    test('AppConfigModel parses inspection_status list correctly', () {
      final rawConfig = {
        'success': true,
        'data': {
          'name': 'PB Twins Digitech',
          'version': '1.0.0',
          'env': 'production',
          'inspection_status': [
            {'key': 'cleaned', 'value': 'Cleaned'},
            {'key': 'needs_attention', 'value': 'Needs Attention'},
            {'key': 'not_cleaned', 'value': 'Not Cleaned'},
          ],
        },
      };

      final config = AppConfigModel.fromJson(rawConfig);
      expect(config.inspectionStatuses.length, 3);
      expect(config.inspectionStatuses[0].key, 'cleaned');
      expect(config.inspectionStatuses[0].value, 'Cleaned');
      expect(config.inspectionStatuses[1].key, 'needs_attention');
      expect(config.inspectionStatuses[2].key, 'not_cleaned');
      expect(config.toJson()['inspection_status'].length, 3);
    });

    test('AppConfigModel parses operation_status list correctly', () {
      final rawConfig = {
        'success': true,
        'data': {
          'name': 'PB Twins Digitech',
          'version': '1.0.0',
          'env': 'production',
          'operation_status': [
            {'key': 'open', 'value': 'Open'},
            {'key': 'close', 'value': 'Close'},
          ],
        },
      };

      final config = AppConfigModel.fromJson(rawConfig);
      expect(config.operationStatuses.length, 2);
      expect(config.operationStatus.length, 2);
      expect(config.operationStatuses[0].key, 'open');
      expect(config.operationStatuses[0].value, 'Open');
      expect(config.operationStatuses[1].key, 'close');
      expect(config.operationStatuses[1].value, 'Close');
      expect(config.toJson()['operation_status'].length, 2);
    });
  });

  group('HotspotCleaningModel Tests', () {
    test('Parses from full JSON and serializes back', () {
      final json = {
        'id': 45,
        'district_code': 'TN09',
        'block_code': 'BLK0901',
        'panchayat_code': 'PNC090102',
        'hotspot_id': 22,
        'hotspot_code': 'HSP015',
        'hotspot_cleaned': 'YES',
        'cleaning_date': '26-09-2026',
        'cleaned_by': 10,
        'status': 'in_progress',
        'remarks': 'Morning clearing done',
        'team_members': 1,
        'before_photos': ['https://example.com/b1.jpg'],
        'during_photos': ['https://example.com/d1.jpg'],
        'after_photos': ['https://example.com/a1.jpg'],
      };

      final model = HotspotCleaningModel.fromJson(json);
      expect(model.id, 45);
      expect(model.districtCode, 'TN09');
      expect(model.hotspotId, 22);
      expect(model.hotspotCode, 'HSP015');
      expect(model.hotspotCleaned, 'YES');
      expect(model.cleaningDate, '26-09-2026');
      expect(model.cleanedBy, 10);
      expect(model.status, 'in_progress');
      expect(model.teamMembers, 1);
      expect(model.beforePhotos.length, 1);
      expect(model.duringPhotos.length, 1);
      expect(model.afterPhotos.length, 1);

      final outJson = model.toJson();
      expect(outJson['hotspot_code'], 'HSP015');
      expect(outJson['team_members'], 1);
      expect(outJson['before_photos'], ['https://example.com/b1.jpg']);
    });

    test('Verifies Hotspot Cleaning Postman payload structure', () {
      final json = {
        'hotspot_id': 1,
        'hotspot_code': 'HS001',
        'district_code': 'TN04',
        'block_code': 'BLK0401',
        'panchayat_code': 'PNC040101',
        'hotspot_cleaned': 'YES',
        'cleaning_date': '2026-10-26',
        'cleaned_by': 3,
        'status': 'completed',
        'total_weight_kg': '150.50',
        'hotsport_collection_id': 1,
        'team_members': ['Ramesh'],
        'remarks': 'Hotspot cleaned thoroughly and waste mapped to compost unit.',
        'before_photos': [],
        'during_photos': [],
        'after_photos': [],
      };

      final model = HotspotCleaningModel.fromJson(json);
      expect(model.hotspotId, 1);
      expect(model.hotspotCode, 'HS001');
      expect(model.districtCode, 'TN04');
      expect(model.blockCode, 'BLK0401');
      expect(model.panchayatCode, 'PNC040101');
      expect(model.hotspotCleaned, 'YES');
      expect(model.cleaningDate, '2026-10-26');
      expect(model.cleanedBy, 3);
      expect(model.status, 'completed');
      expect(model.totalWeightKg, '150.50');
      expect(model.hotsportCollectionId, 1);
      expect(model.teamMembersList, ['Ramesh']);
      expect(model.remarks, 'Hotspot cleaned thoroughly and waste mapped to compost unit.');

      final out = model.toJson();
      expect(out['total_weight_kg'], '150.50');
      expect(out['hotsport_collection_id'], 1);
      expect(out['team_members'], ['Ramesh']);
    });
  });

  group('CscModel Tests', () {
    test('Parses from JSON and serializes back', () {
      final json = {
        'id': 12,
        'csc_code': 'CSC001',
        'csc_name': 'Main CSC',
        'is_active': 1,
        'worker_id': 10,
        'inspection_date': '2026-09-26T00:00:00.000Z',
        'latitude': '12.9716',
        'longitude': '77.5946',
        'photo_before': 'https://example.com/before.jpg',
        'photo_after': 'https://example.com/after.jpg',
        'photo_complete': 'https://example.com/complete.jpg',
      };

      final model = CscModel.fromJson(json);
      expect(model.id, 12);
      expect(model.cscCode, 'CSC001');
      expect(model.cscName, 'Main CSC');
      expect(model.isActive, true);
      expect(model.workerId, 10);
      expect(model.inspectionDate != null, true);
      expect(model.photoBefore, 'https://example.com/before.jpg');

      final outJson = model.toJson();
      expect(outJson['csc_code'], 'CSC001');
      expect(outJson['is_active'], true);
    });
  });

  group('ConfigDoorToDoor Tests', () {
    test('Parses from JSON and serializes back correctly', () {
      final json = {
        'id': 1,
        'district_code': 'TN04',
        'block_code': 'BLK0401',
        'panchayat_code': 'PNC040101',
        'collection_date': '2026-09-29',
        'weight': '125.50',
        'vehicle_number': 'TN37CZ1234',
        'habitation': 'North Ward',
        'street': 'Temple Street',
        'driver_id': 10,
        'worker_ids': [1, 2, 3],
        'compost_unit_id': 5,
      };

      final d2d = ConfigDoorToDoor.fromJson(json);
      expect(d2d.id, 1);
      expect(d2d.districtCode, 'TN04');
      expect(d2d.blockCode, 'BLK0401');
      expect(d2d.panchayatCode, 'PNC040101');
      expect(d2d.collectionDate, '2026-09-29');
      expect(d2d.weight, '125.50');
      expect(d2d.vehicleNumber, 'TN37CZ1234');
      expect(d2d.habitation, 'North Ward');
      expect(d2d.street, 'Temple Street');
      expect(d2d.driverId, 10);
      expect(d2d.workerIds, [1, 2, 3]);
      expect(d2d.compostUnitId, 5);

      final outJson = d2d.toJson();
      expect(outJson['vehicle_number'], 'TN37CZ1234');
      expect(outJson['weight'], '125.50');
      expect(outJson['worker_ids'], [1, 2, 3]);
    });
  });
}
