import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mcc_monitoring/core/network/result.dart';
import 'package:mcc_monitoring/features/compost_operations/data/models/compost_operation_model.dart';
import 'package:mcc_monitoring/features/compost_operations/domain/entities/compost_operation_entity.dart';
import 'package:mcc_monitoring/features/compost_operations/domain/entities/compost_create_form_data.dart';
import 'package:mcc_monitoring/features/compost_operations/domain/entities/compost_unit_inspection_entity.dart';
import 'package:mcc_monitoring/features/compost_operations/domain/repositories/compost_operations_repository.dart';
import 'package:mcc_monitoring/features/compost_operations/domain/usecases/compost_operations_usecases.dart';
import 'package:mcc_monitoring/features/compost_operations/presentation/bloc/compost_operations_bloc.dart';
import 'package:mcc_monitoring/features/mcc_operations/data/models/mcc_operation_model.dart';
import 'package:mcc_monitoring/features/mcc_operations/domain/entities/mcc_operation_entity.dart';
import 'package:mcc_monitoring/features/mcc_operations/domain/repositories/mcc_operations_repository.dart';
import 'package:mcc_monitoring/features/mcc_operations/domain/usecases/mcc_operations_usecases.dart';
import 'package:mcc_monitoring/features/mcc_operations/presentation/bloc/mcc_operations_bloc.dart';

// Fake Compost Repo for Bloc testing
class FakeCompostOperationsRepository implements CompostOperationsRepository {
  final List<CompostOperationEntity> operations;
  FakeCompostOperationsRepository(this.operations);

  @override
  Future<Result<List<CompostOperationEntity>>> getCompostOperations({
    int page = 1,
  }) async =>
      Success(operations);

  @override
  Future<Result<List<ProcessingUnitOption>>> getMccUnits(String districtCode) async =>
      const Success([]);

  @override
  Future<Result<List<ProcessingUnitOption>>> getPwmuUnits(String districtCode) async =>
      const Success([]);

  @override
  Future<Result<List<ProcessingUnitOption>>> getSegregationUnits(String districtCode) async =>
      const Success([]);

  @override
  Future<Result<List<ProcessingUnitOption>>> getVermicompostUnits(String districtCode) async =>
      const Success([]);

  @override
  Future<Result<List<ProcessingUnitOption>>> getOtherUnits(String districtCode) async =>
      const Success([]);

  @override
  Future<Result<Map<String, dynamic>>> updateCompostOperation({
    required int id,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic compostUnitId,
    required double wetWaste,
    required double dryWaste,
    required double plasticWaste,
    required double sanitaryWaste,
    required double electronicWaste,
    double? totalWeightKg,
    dynamic existingPhotos,
    dynamic mccUnitId,
    dynamic segregationUnitId,
    dynamic vermicompostUnitId,
    dynamic plasticUnitId,
    dynamic otherUnitId,
    double? mccWeight,
    double? segregationWeight,
    double? vermicompostWeight,
    double? plasticWeight,
    double? otherWeight,
    double? balanceWeight,
    String? remarks,
    String status = 'N',
    List<File> photos = const [],
  }) async =>
      const Success({'message': 'Updated'});

  @override
  Future<Result<Map<String, dynamic>>> deleteCompostOperation(int id) async =>
      const Success({'message': 'Deleted'});

  @override
  Future<Result<List<CompostUnitInspectionEntity>>> getCompostUnitInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic operationId,
  }) async =>
      const Success([]);

  @override
  Future<Result<Map<String, dynamic>>> submitCompostUnitInspection({
    required dynamic operationId,
    dynamic inspectionId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
    String returnTo = 'inspection_list',
  }) async =>
      const Success({'message': 'Inspection submitted'});

  @override
  Future<Result<CompostCreateFormData>> getCompostCreateFormData() async =>
      const Success(CompostCreateFormData());
}

// Fake MCC Repo for Bloc testing
class FakeMccOperationsRepository implements MccOperationsRepository {
  final List<MccOperationEntity> operations;
  FakeMccOperationsRepository(this.operations);

  @override
  Future<Result<MccOperationsResultData>> getMccOperations({
    int page = 1,
    MccOperationFilter? filter,
  }) async =>
      Success(MccOperationsResultData(items: operations));

  @override
  Future<Result<Map<String, dynamic>>> createMccOperation({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic mccId,
    dynamic shedUnitId,
    dynamic compostUnitId,
    required String machineDate,
    required double totalWeight,
    required double shedWeight,
    required double balanceWeight,
    int? pitNumber,
    double? pitWeightEntry,
    String? remarks,
    List<File> photos = const [],
    List<File> pitPhotos = const [],
  }) async =>
      const Success({'message': 'Created'});
}

void main() {
  group('CompostOperationModel Tests', () {
    final sampleCompostJson = {
      'id': 2,
      'district_code': 'TN04',
      'block_code': 'BLK0412',
      'panchayat_code': 'PNC041207',
      'compost_unit_id': 2,
      'operation_date': '2026-10-07T00:00:00.000000Z',
      'total_weight_kg': '300.00',
      'wet_waste_received': '150.00',
      'dry_waste_received': '50.00',
      'plastic_waste_received': '25.00',
      'sanitary_waste_received': '15.00',
      'electronic_waste_received': '5.00',
      'balance_weight': '125.00',
      'status': 'C',
      'remarks': 'Testing remarks',
      'photos': [
        'https://pbtwinsdigitech.com/storage/compost-unit-operations/NSKXGd1KTIuLI3QM8zl0nfPTcWD6Mcq2VIC3RVj7.jpg'
      ],
      'mcc_unit_id': 2,
      'plastic_unit_id': 2,
      'district': {
        'district_code': 'TN04',
        'translations': {
          'en': {'name': 'Coimbatore'},
          'ta': {'name': 'கோயம்புத்தூர்'}
        }
      },
      'block': {
        'block_code': 'BLK0412',
        'translations': {
          'en': {'name': 'Thondamuthur'},
          'ta': {'name': 'தொண்டாமுத்தூர்'}
        }
      },
      'panchayat': {
        'panchayat_code': 'PNC041207',
        'translations': {
          'en': {'name': 'Perur Chettipalayam'},
          'ta': {'name': 'பேரூர் செட்டிபாளையம்'}
        }
      },
      'compost_unit': {
        'id': 2,
        'compost_unit_id': 'COM-0010',
        'compost_name': 'COMPOST PIT PERURCHETTIPALAYAM',
      }
    };

    test('Parses from JSON with Status C correctly (Hide edit, isConfirmed=true)', () {
      final model = CompostOperationModel.fromJson(sampleCompostJson);

      expect(model.id, 2);
      expect(model.districtCode, 'TN04');
      expect(model.blockCode, 'BLK0412');
      expect(model.panchayatCode, 'PNC041207');
      expect(model.totalWeightKg, '300.00');
      expect(model.wetWasteReceived, '150.00');
      expect(model.dryWasteReceived, '50.00');
      expect(model.plasticWasteReceived, '25.00');
      expect(model.sanitaryWasteReceived, '15.00');
      expect(model.electronicWasteReceived, '5.00');
      expect(model.status, 'C');
      expect(model.isConfirmed, true);
      expect(model.canEdit, false); // Status C hides edit!
      expect(model.photos.length, 1);
      expect(model.mccUnitId, 2);
      expect(model.plasticUnitId, 2);

      // Translations
      expect(model.district?.getName('en'), 'Coimbatore');
      expect(model.district?.getName('ta'), 'கோயம்புத்தூர்');
      expect(model.block?.getName('en'), 'Thondamuthur');
      expect(model.panchayat?.getName('en'), 'Perur Chettipalayam');
      expect(model.compostUnit?.displayName, 'COM-0010 - COMPOST PIT PERURCHETTIPALAYAM');
    });

    test('Status N enables edit (canEdit=true, isConfirmed=false)', () {
      final jsonN = Map<String, dynamic>.from(sampleCompostJson);
      jsonN['status'] = 'N';

      final model = CompostOperationModel.fromJson(jsonN);
      expect(model.status, 'N');
      expect(model.isConfirmed, false);
      expect(model.canEdit, true); // Status N allows editing!
    });

    test('Status Y enables edit (canEdit=true, isConfirmed=false)', () {
      final jsonY = Map<String, dynamic>.from(sampleCompostJson);
      jsonY['status'] = 'Y';

      final model = CompostOperationModel.fromJson(jsonY);
      expect(model.status, 'Y');
      expect(model.isConfirmed, false);
      expect(model.canEdit, true); // Status Y allows editing!
    });

    test('ProcessingUnitOptionModel parses across various unit key formats', () {
      final mccJson = {'id': 4, 'mcc_unit_id': 'MCC-0012', 'mcc_name': 'Theethipalayam MCC'};
      final option = ProcessingUnitOptionModel.fromJson(mccJson);
      expect(option.id, 4);
      expect(option.unitCode, 'MCC-0012');
      expect(option.unitName, 'Theethipalayam MCC');
      expect(option.displayName, 'MCC-0012 - Theethipalayam MCC');

      final segJson = {'id': 3, 'shed_unit_id': 'SEG-0010', 'shed_name': 'Perur Shed'};
      final segOption = ProcessingUnitOptionModel.fromJson(segJson);
      expect(segOption.unitCode, 'SEG-0010');
      expect(segOption.unitName, 'Perur Shed');
    });
  });

  group('MccOperationModel Tests', () {
    final sampleMccJson = {
      'id': 2,
      'district_code': 'TN04',
      'block_code': 'BLK0412',
      'panchayat_code': 'PNC041207',
      'total_weight': '150.00',
      'shed_weight': '50.00',
      'balance_weight': '100.00',
      'mcc_id': 2,
      'shed_unit_id': 3,
      'machine_date': '2026-10-07T00:00:00.000000Z',
      'remarks': 'Morning shift MCC shredding',
      'photos': [
        'https://pbtwinsdigitech.com/storage/compost-unit-operations/test.jpg'
      ],
      'district': {
        'district_code': 'TN04',
        'translations': {
          'en': {'name': 'Coimbatore'},
          'ta': {'name': 'கோயம்புத்தூர்'}
        }
      },
      'block': {
        'block_code': 'BLK0412',
        'translations': {
          'en': {'name': 'Thondamuthur'},
        }
      },
      'panchayat': {
        'panchayat_code': 'PNC041207',
        'translations': {
          'en': {'name': 'Perur Chettipalayam'},
        }
      }
    };

    test('Parses MCC Operation from JSON and calculates weights correctly', () {
      final model = MccOperationModel.fromJson(sampleMccJson);

      expect(model.id, 2);
      expect(model.districtCode, 'TN04');
      expect(model.blockCode, 'BLK0412');
      expect(model.panchayatCode, 'PNC041207');
      expect(model.totalWeight, 150.0);
      expect(model.shedWeight, 50.0);
      expect(model.balanceWeight, 100.0);
      expect(model.mccId, 2);
      expect(model.shedUnitId, 3);
      expect(model.remarks, 'Morning shift MCC shredding');
      expect(model.photos.length, 1);

      // Localized names
      expect(model.getDistrictName('en'), 'Coimbatore');
      expect(model.getDistrictName('ta'), 'கோயம்புத்தூர்');
      expect(model.getBlockName('en'), 'Thondamuthur');
      expect(model.getPanchayatName('en'), 'Perur Chettipalayam');
    });

    test('Serializes to JSON accurately', () {
      final model = MccOperationModel.fromJson(sampleMccJson);
      final json = model.toJson();

      expect(json['id'], 2);
      expect(json['district_code'], 'TN04');
      expect(json['total_weight'], 150.0);
      expect(json['shed_weight'], 50.0);
      expect(json['balance_weight'], 100.0);
    });
  });

  group('CompostOperationsBloc Tests', () {
    test('LoadCompostOperationsRequested populates state and calculates counts', () async {
      final item1 = CompostOperationModel.fromJson({
        'id': 1,
        'district_code': 'TN04',
        'block_code': 'BLK0412',
        'panchayat_code': 'PNC041207',
        'total_weight_kg': '200.00',
        'status': 'C',
      });
      final item2 = CompostOperationModel.fromJson({
        'id': 2,
        'district_code': 'TN04',
        'block_code': 'BLK0412',
        'panchayat_code': 'PNC041207',
        'total_weight_kg': '100.00',
        'status': 'N',
      });

      final repo = FakeCompostOperationsRepository([item1, item2]);
      final bloc = CompostOperationsBloc(
        getCompostOperationsUseCase: GetCompostOperationsUseCase(repo),
        deleteCompostOperationUseCase: DeleteCompostOperationUseCase(repo),
      );

      bloc.add(const LoadCompostOperationsRequested());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<CompostOperationsState>((s) => s.isLoading == true),
          predicate<CompostOperationsState>((s) {
            return s.isLoading == false &&
                s.allItems.length == 2 &&
                s.confirmedCount == 1 &&
                s.newCount == 1 &&
                s.totalWeight == 300.0;
          }),
        ]),
      );
    });

    test('FilterCompostOperationsEvent filters by status C', () async {
      final item1 = CompostOperationModel.fromJson({
        'id': 1,
        'district_code': 'TN04',
        'block_code': 'BLK0412',
        'panchayat_code': 'PNC041207',
        'total_weight_kg': '200.00',
        'status': 'C',
      });
      final item2 = CompostOperationModel.fromJson({
        'id': 2,
        'district_code': 'TN04',
        'block_code': 'BLK0412',
        'panchayat_code': 'PNC041207',
        'total_weight_kg': '100.00',
        'status': 'N',
      });

      final repo = FakeCompostOperationsRepository([item1, item2]);
      final bloc = CompostOperationsBloc(
        getCompostOperationsUseCase: GetCompostOperationsUseCase(repo),
        deleteCompostOperationUseCase: DeleteCompostOperationUseCase(repo),
      );

      bloc.add(const LoadCompostOperationsRequested());
      await bloc.stream.firstWhere((s) => !s.isLoading);

      bloc.add(const FilterCompostOperationsEvent(statusFilter: 'C'));
      await expectLater(
        bloc.stream,
        emits(predicate<CompostOperationsState>((s) {
          return s.statusFilter == 'C' && s.filteredItems.length == 1 && s.filteredItems.first.id == 1;
        })),
      );
    });

    test('FilterCompostOperationsEvent filters by status Y', () async {
      final item1 = CompostOperationModel.fromJson({
        'id': 1,
        'district_code': 'TN04',
        'block_code': 'BLK0412',
        'panchayat_code': 'PNC041207',
        'total_weight_kg': '200.00',
        'status': 'C',
      });
      final item2 = CompostOperationModel.fromJson({
        'id': 2,
        'district_code': 'TN04',
        'block_code': 'BLK0412',
        'panchayat_code': 'PNC041207',
        'total_weight_kg': '100.00',
        'status': 'Y',
      });
      final item3 = CompostOperationModel.fromJson({
        'id': 3,
        'district_code': 'TN04',
        'block_code': 'BLK0412',
        'panchayat_code': 'PNC041207',
        'total_weight_kg': '50.00',
        'status': 'N',
      });

      final repo = FakeCompostOperationsRepository([item1, item2, item3]);
      final bloc = CompostOperationsBloc(
        getCompostOperationsUseCase: GetCompostOperationsUseCase(repo),
        deleteCompostOperationUseCase: DeleteCompostOperationUseCase(repo),
      );

      bloc.add(const LoadCompostOperationsRequested());
      await bloc.stream.firstWhere((s) => !s.isLoading);

      bloc.add(const FilterCompostOperationsEvent(statusFilter: 'Y'));
      await expectLater(
        bloc.stream,
        emits(predicate<CompostOperationsState>((s) {
          return s.statusFilter == 'Y' && s.filteredItems.length == 1 && s.filteredItems.first.id == 2;
        })),
      );
    });
  });

  group('MccOperationsBloc Tests', () {
    test('LoadMccOperationsRequested calculates weights and aggregates correctly', () async {
      final op1 = MccOperationModel.fromJson({
        'id': 1,
        'district_code': 'TN04',
        'block_code': 'BLK0412',
        'panchayat_code': 'PNC041207',
        'total_weight': '500.0',
        'shed_weight': '300.0',
        'balance_weight': '200.0',
        'machine_date': '2026-10-07',
      });
      final op2 = MccOperationModel.fromJson({
        'id': 2,
        'district_code': 'TN04',
        'block_code': 'BLK0412',
        'panchayat_code': 'PNC041207',
        'total_weight': '250.0',
        'shed_weight': '150.0',
        'balance_weight': '100.0',
        'machine_date': '2026-10-08',
      });

      final repo = FakeMccOperationsRepository([op1, op2]);
      final bloc = MccOperationsBloc(
        getMccOperationsUseCase: GetMccOperationsUseCase(repo),
        createMccOperationUseCase: CreateMccOperationUseCase(repo),
      );

      bloc.add(const LoadMccOperationsRequested());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<MccOperationsState>((s) => s.isLoading == true),
          predicate<MccOperationsState>((s) {
            return s.isLoading == false &&
                s.allItems.length == 2 &&
                s.totalWeight == 750.0 &&
                s.totalShedWeight == 450.0 &&
                s.totalBalanceWeight == 300.0;
          }),
        ]),
      );
    });
  });
}

