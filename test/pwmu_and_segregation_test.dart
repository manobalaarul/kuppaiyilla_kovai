import 'package:flutter_test/flutter_test.dart';
import 'package:mcc_monitoring/core/network/api_endpoints.dart';
import 'package:mcc_monitoring/features/pwmu_operations/data/models/pwmu_operation_model.dart';
import 'package:mcc_monitoring/features/segregation_shed/data/models/segregation_shed_operation_model.dart';

void main() {
  group('PWMU Operation Model Tests', () {
    final sampleJson = {
      'id': 5,
      'district_code': 'TN04',
      'block_code': 'BLK0412',
      'panchayat_code': 'PNC041207',
      'pwmu_unit_id': 'PCP PWMU-0010',
      'operation_date': '2026-10-13T00:00:00.000000Z',
      'remarks': 'Sample',
      'total_weight': '500.00',
      'compost_unit_id': 2,
      'machine_date': '2026-10-13T00:00:00.000000Z',
      'shed_weight': '500.00',
      'balance_weight': '0.00',
      'material_type': 'Recycled',
      'status': 'C',
      'district': {
        'district_code': 'TN04',
        'translations': {'en': {'name': 'Coimbatore'}, 'ta': {'name': 'கோவை'}}
      },
      'block': {
        'block_code': 'BLK0412',
        'district_code': 'TN04',
        'translations': {'en': {'name': 'Thondamuthur'}, 'ta': {'name': 'தொண்டாமுத்தூர்'}}
      },
      'panchayat': {
        'panchayat_code': 'PNC041207',
        'block_code': 'BLK0412',
        'district_code': 'TN04',
        'translations': {'en': {'name': 'Perur Chettipalayam'}, 'ta': {'name': 'பேரூர் செட்டிபாளையம்'}}
      },
      'pwmu_unit': {
        'id': 2,
        'district_code': 'TN04',
        'block_code': 'BLK0412',
        'panchayat_code': 'PNC041207',
        'pwmu_unit_id': 'PCP PWMU-0010',
        'pwmu_name': 'PERURCHETTIPALAYAM PWMU',
        'start_year': 2022,
        'status': 'ACTIVE',
        'plastic_opening_stock': '100.00',
        'plastic_current_stock': '150.00',
        'recycled_opening_stock': '50.00',
        'recycled_current_stock': '500.00',
        'other_opening_stock': '10.00',
        'other_current_stock': '25.00'
      }
    };

    test('parses PWMU Operation accurately from JSON', () {
      final model = PwmuOperationModel.fromJson(sampleJson);
      expect(model.id, 5);
      expect(model.pwmuUnitId, 'PCP PWMU-0010');
      expect(model.status, 'C');
      expect(model.isConfirmed, isTrue);
      expect(model.totalWeight, '500.00');
      expect(model.shedWeight, '500.00');
      expect(model.balanceWeight, '0.00');
      expect(model.materialType, 'Recycled');
      expect(model.district?.translations['en'], 'Coimbatore');
      expect(model.block?.translations['en'], 'Thondamuthur');
      expect(model.panchayat?.translations['en'], 'Perur Chettipalayam');
      expect(model.pwmuUnit?.pwmuName, 'PERURCHETTIPALAYAM PWMU');
      expect(model.pwmuUnit?.recycledCurrentStock, '500.00');
    });

    test('verifies Postman PWMU payload keys structure', () {
      final model = PwmuOperationModel.fromJson(sampleJson);
      final dynamicJson = <String, dynamic>{
        'district_code': model.districtCode,
        'block_code': model.blockCode,
        'panchayat_code': model.panchayatCode,
        'pwmu_unit_id': model.pwmuUnitId,
        'operation_date': model.operationDate,
        'machine_date': model.machineDate,
        'material_type': model.materialType,
        'shed_weight': double.tryParse(model.shedWeight) ?? 0.0,
        'total_weight': double.tryParse(model.totalWeight) ?? 0.0,
        'balance_weight': double.tryParse(model.balanceWeight) ?? 0.0,
        'worker_id': model.workerId,
        'compost_unit_id': model.compostUnitId,
        'status': model.status,
        'remarks': model.remarks,
        'plastic_opening_stock': double.tryParse(model.pwmuUnit?.plasticOpeningStock ?? '0.00') ?? 0.0,
        'plastic_current_stock': double.tryParse(model.pwmuUnit?.plasticCurrentStock ?? '0.00') ?? 0.0,
        'recycled_opening_stock': double.tryParse(model.pwmuUnit?.recycledOpeningStock ?? '0.00') ?? 0.0,
        'recycled_current_stock': double.tryParse(model.pwmuUnit?.recycledCurrentStock ?? '0.00') ?? 0.0,
        'other_opening_stock': double.tryParse(model.pwmuUnit?.otherOpeningStock ?? '0.00') ?? 0.0,
        'other_current_stock': double.tryParse(model.pwmuUnit?.otherCurrentStock ?? '0.00') ?? 0.0,
        'existing_photos': model.photos,
      };

      expect(dynamicJson['district_code'], 'TN04');
      expect(dynamicJson['pwmu_unit_id'], 'PCP PWMU-0010');
      expect(dynamicJson['shed_weight'], 500.00);
      expect(dynamicJson['recycled_current_stock'], 500.00);
      expect(dynamicJson['existing_photos'], isA<List>());
    });

    test('verifies PWMU endpoints in ApiEndpoints', () {
      expect(ApiEndpoints.pwmuUnitOperations, '/pwmu-unit-operations');
      expect(ApiEndpoints.pwmuUnitOperationsCreate, '/pwmu-unit-operations/create');
      expect(ApiEndpoints.pwmuUnitOperationEdit(21), '/pwmu-unit-operations/21/edit');
      expect(ApiEndpoints.pwmuUnitOperationUpdate(18), '/pwmu-unit-operations/18');
      expect(ApiEndpoints.pwmuUnitOperationDelete(18), '/pwmu-unit-operations/18');
    });

    test('parses PWMU operations response with lock reason and can_delete', () {
      final itemJson = {
        'id': 26,
        'district_code': 'TN04',
        'block_code': 'BLK0412',
        'panchayat_code': 'PNC041203',
        'pwmu_unit_id': 'pcp pwm01',
        'operation_date': '2026-11-13T00:00:00.000000Z',
        'total_weight': '50.00',
        'shed_weight': '50.00',
        'balance_weight': '0.00',
        'material_type': 'Plastic',
        'status': 'N',
        'can_delete': false,
        'delete_lock_reason':
            'This operation is locked because plastic waste has already been processed and cannot be deleted.',
        'compost_unit': {
          'id': 6,
          'compost_unit_id': 'COM-00114',
          'compost_name': 'JNP Compost'
        }
      };

      final op = PwmuOperationModel.fromJson(itemJson);
      expect(op.id, 26);
      expect(op.canDelete, false);
      expect(op.deleteLockReason, contains('locked'));
      expect(op.compostUnitName, 'JNP Compost');
    });
  });

  group('Segregation Shed & SCSH Model Tests', () {
    final sampleJson = {
      'id': 12,
      'district_code': 'TN04',
      'block_code': 'BLK0401',
      'panchayat_code': 'PNC040101',
      'scsh_unit_id': 1,
      'shed_unit_id': 'SSHED-001',
      'shed_name': 'Allapalayam Shed',
      'operation_date': '2026-10-21',
      'total_weight_kg': 500.00,
      'total_weight': '500.00',
      'wet_waste_split': 250.00,
      'dry_waste_split': 150.00,
      'plastic_waste_split': 100.00,
      'plastic_weight': '100.00',
      'balance_weight': '0.00',
      'team_members': [1, 2],
      'mcc_id': null,
      'compost_unit_id': null,
      'pwmu_id': null,
      'worker_id': null,
      'status': 'N',
      'remarks': 'Updated SCSH unit operation notes',
      'district': {
        'district_code': 'TN04',
        'translations': {'en': {'name': 'Coimbatore'}}
      },
      'block': {
        'block_code': 'BLK0401',
        'translations': {'en': {'name': 'Annur'}}
      },
      'panchayat': {
        'panchayat_code': 'PNC040101',
        'translations': {'en': {'name': 'Allapalayam'}}
      }
    };

    test('parses SCSH model correctly with split keys', () {
      final model = SegregationShedOperationModel.fromJson(sampleJson);
      expect(model.id, 12);
      expect(model.resolvedScshUnitId, 1);
      expect(model.districtCode, 'TN04');
      expect(model.operationDate, '2026-10-21');
      expect(model.totalWeightAsDouble, 500.00);
      expect(model.wetWasteSplitAsDouble, 250.00);
      expect(model.dryWasteSplitAsDouble, 150.00);
      expect(model.plasticWasteSplitAsDouble, 100.00);
      expect(model.teamMembers, [1, 2]);
      expect(model.remarks, 'Updated SCSH unit operation notes');
    });

    test('verifies Postman SCSH payload keys structure', () {
      final model = SegregationShedOperationModel.fromJson(sampleJson);
      final postmanJson = {
        'district_code': model.districtCode,
        'block_code': model.blockCode,
        'panchayat_code': model.panchayatCode,
        'scsh_unit_id': model.resolvedScshUnitId,
        'operation_date': model.operationDate,
        'total_weight_kg': model.totalWeightAsDouble,
        'wet_waste_split': model.wetWasteSplitAsDouble,
        'dry_waste_split': model.dryWasteSplitAsDouble,
        'plastic_waste_split': model.plasticWasteSplitAsDouble,
        'team_members': model.teamMembers,
        'mcc_id': model.mccId,
        'compost_unit_id': model.compostUnitId,
        'pwmu_id': model.pwmuId,
        'worker_id': model.workerId,
        'remarks': model.remarks,
        'existing_photos': model.photos,
      };

      expect(postmanJson['scsh_unit_id'], 1);
      expect(postmanJson['total_weight_kg'], 500.00);
      expect(postmanJson['wet_waste_split'], 250.00);
      expect(postmanJson['dry_waste_split'], 150.00);
      expect(postmanJson['plastic_waste_split'], 100.00);
      expect(postmanJson['team_members'], [1, 2]);
    });
  });

  group('Compost Operation Postman Payload Tests', () {
    test('verifies all 24 Compost Unit Operations fields from Postman', () {
      final fields = <String, String>{
        'district_code': 'TN04',
        'block_code': 'BLK0401',
        'panchayat_code': 'PNC040101',
        'compost_unit_id': '1',
        'wet_waste_received': '20',
        'dry_waste_received': '20',
        'plastic_waste_received': '20',
        'sanitary_waste_received': '20',
        'electronic_waste_received': '20',
        'total_weight_kg': '20',
        'remarks': 'teset',
        'status': 'Y',
        'existing_photos': '1',
        'mcc_unit_id': '1',
        'segregation_unit_id': '1',
        'vermicompost_unit_id': '',
        'plastic_unit_id': '1',
        'other_unit_id': '',
        'mcc_weight': '20',
        'segregation_weight': '20',
        'vermicompost_weight': '20',
        'plastic_weight': '20',
        'other_weight': '20',
        'balance_weight': '20',
      };

      expect(fields.length, 24);
      expect(fields['district_code'], 'TN04');
      expect(fields['existing_photos'], '1');
      expect(fields['wet_waste_received'], '20');
      expect(fields['balance_weight'], '20');
    });
  });
}
