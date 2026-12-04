import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mcc_monitoring/core/network/result.dart';
import 'package:mcc_monitoring/features/vermicompost_operations/data/models/vermicompost_operation_model.dart';
import 'package:mcc_monitoring/features/vermicompost_operations/domain/entities/vermicompost_operation_entity.dart';
import 'package:mcc_monitoring/features/vermicompost_operations/domain/repositories/vermicompost_operations_repository.dart';
import 'package:mcc_monitoring/features/vermicompost_operations/domain/usecases/vermicompost_operations_usecases.dart';
import 'package:mcc_monitoring/features/vermicompost_operations/presentation/bloc/vermicompost_operations_bloc.dart';
import 'package:mcc_monitoring/features/vermicompost_operations/presentation/bloc/vermicompost_operations_event.dart';
import 'package:mcc_monitoring/features/vermicompost_operations/presentation/bloc/vermicompost_operations_state.dart';

class FakeVermicompostRepository implements VermicompostOperationsRepository {
  final List<VermicompostOperationEntity> operations;
  final List<VermicompostIncomingTransferEntity> transfers;
  final VermicompostSummaryEntity summary;

  FakeVermicompostRepository({
    this.operations = const [],
    this.transfers = const [],
    this.summary = const VermicompostSummaryEntity(
      totalIncomingStock: 140.0,
      totalSheddedWeight: 190.0,
      availableStockBalance: 0.0,
    ),
  });

  @override
  Future<Result<Map<String, dynamic>>> getVermicompostOperations({
    int page = 1,
    VermicompostOperationFilter? filter,
  }) async {
    return Success({
      'items': operations,
      'transfers': transfers,
      'summary': summary,
    });
  }

  @override
  Future<Result<VermicompostCreateFormData>> getVermicompostCreateFormData({
    required dynamic vermicompostUnitId,
  }) async {
    return const Success(
      VermicompostCreateFormData(
        selectedUnitId: 6,
        vermicompostName: 'Test Vermicompost',
        noOfPits: 45,
        availableStock: 0.0,
        stockSummary: VermicompostSummaryEntity(
          totalIncomingStock: 0.0,
          totalSheddedWeight: 50.0,
          availableStockBalance: 0.0,
        ),
        pits: [
          VermicompostPitEntity(
            unitId: 6,
            pitNumber: 1,
            fillCount: 1,
            maxFills: 3,
            canFill: false,
            reason:
                'Pit 1 has completed Fill 1 of 3. Waiting for other pits in batch to complete their turn.',
            statusLabel: 'Fill 1/3 Done — Waiting for Next Round',
          ),
        ],
      ),
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> createVermicompostOperation({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic vermicompostUnitId,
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
  }) async {
    return const Success({'message': 'Operation created successfully'});
  }

  @override
  Future<Result<Map<String, dynamic>>> updateVermicompostOperation({
    required int id,
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic vermicompostUnitId,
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
  }) async {
    return const Success({'message': 'Operation updated successfully'});
  }

  @override
  Future<Result<Map<String, dynamic>>> confirmIncomingTransfer({
    required int transferId,
    required bool isConfirmed,
  }) async {
    return const Success({'message': 'Transfer confirmed'});
  }
}

void main() {
  group('VermicompostOperationModel Tests', () {
    test('Parses processed operation JSON correctly', () {
      final json = {
        'id': 17,
        'district_code': 'TN04',
        'block_code': 'BLK0401',
        'panchayat_code': 'PNC040101',
        'operation_date': '2026-11-07T00:00:00.000000Z',
        'worker_id': null,
        'photos': null,
        'remarks': 'Morning processing',
        'total_weight': '50.00',
        'compost_unit_id': 3,
        'shed_weight': '40.00',
        'balance_weight': '10.00',
        'pit_number': 1,
        'pit_weight_entry': '35.00',
        'machine_date': '2026-11-07',
        'district': {
          'translations': {
            'en': {'name': 'Coimbatore'}
          }
        },
        'block': {
          'translations': {
            'en': {'name': 'Anaimalai'}
          }
        },
        'panchayat': {
          'translations': {
            'en': {'name': 'Angalakurichi'}
          }
        },
      };

      final model = VermicompostOperationModel.fromJson(json);

      expect(model.id, 17);
      expect(model.districtCode, 'TN04');
      expect(model.totalWeight, 50.0);
      expect(model.shedWeight, 40.0);
      expect(model.balanceWeight, 10.0);
      expect(model.pitNumber, 1);
      expect(model.pitWeightEntry, 35.0);
      expect(model.remarks, 'Morning processing');
      expect(model.districtName, 'Coimbatore');
      expect(model.blockName, 'Anaimalai');
      expect(model.panchayatName, 'Angalakurichi');
    });

    test('Parses incoming transfer JSON correctly', () {
      final json = {
        'id': 1,
        'district_code': 'TN04',
        'block_code': 'BLK0412',
        'panchayat_code': 'PNC041203',
        'district_name': 'Coimbatore',
        'block_name': 'Thondamuthur',
        'panchayat_name': 'Jagirnaickenpalyam',
        'source_compost_unit': 'JNP Compost',
        'vermicompost_unit': 'JNPVERMI 01',
        'transfer_date': '13-11-2026',
        'weight_received': '25.00',
        'receipt_status': 'pending',
      };

      final model = VermicompostIncomingTransferModel.fromJson(json);

      expect(model.id, 1);
      expect(model.sourceCompostUnit, 'JNP Compost');
      expect(model.vermicompostUnit, 'JNPVERMI 01');
      expect(model.weightReceived, 25.0);
      expect(model.isPending, true);
      expect(model.isConfirmed, false);
    });

    test('Parses create form data with 45 pits and sequential rules correctly', () {
      final json = {
        'selected_unit': {
          'id': 6,
          'vermicompost_name': 'Test Vermicompost',
          'no_of_pits': 45,
        },
        'available_stock': 0,
        'stock_summary': {
          'total_incoming_stock': 140,
          'total_processed_or_shed_weight': 190,
          'available_stock': 0,
        },
        'pits': [
          {
            'unit_id': 6,
            'pit_number': 1,
            'can_fill': false,
            'fill_count': 1,
            'max_fills': 3,
            'total_cycle_days': 45,
            'reason':
                'Pit 1 has completed Fill 1 of 3. Waiting for other pits in batch to complete their turn.',
            'status_label': 'Fill 1/3 Done — Waiting for Next Round',
          },
          {
            'unit_id': 6,
            'pit_number': 2,
            'can_fill': true,
            'fill_count': 0,
            'max_fills': 3,
            'total_cycle_days': 45,
            'status_label': 'Ready for Fill 1 of 3',
          }
        ],
      };

      final model = VermicompostCreateFormDataModel.fromJson(json);

      expect(model.selectedUnitId, 6);
      expect(model.vermicompostName, 'Test Vermicompost');
      expect(model.noOfPits, 45);
      expect(model.availableStock, 0.0);
      expect(model.stockSummary.totalIncomingStock, 140.0);
      expect(model.stockSummary.totalSheddedWeight, 190.0);
      expect(model.pits.length, 2);
      expect(model.pits[0].canFill, false);
      expect(model.pits[0].totalCycleDays, 45);
      expect(model.pits[1].canFill, true);
    });
  });

  group('VermicompostOperationsBloc Tests', () {
    late FakeVermicompostRepository fakeRepo;
    late VermicompostOperationsBloc bloc;

    setUp(() {
      fakeRepo = FakeVermicompostRepository(
        operations: const [
          VermicompostOperationEntity(
            id: 17,
            districtCode: 'TN04',
            blockCode: 'BLK0401',
            panchayatCode: 'PNC040101',
            operationDate: '2026-11-07',
            totalWeight: 50.0,
            shedWeight: 40.0,
            balanceWeight: 10.0,
            pitWeightEntry: 35.0,
            districtName: 'Coimbatore',
            blockName: 'Anaimalai',
            panchayatName: 'Angalakurichi',
          ),
        ],
        transfers: const [
          VermicompostIncomingTransferEntity(
            id: 1,
            districtCode: 'TN04',
            blockCode: 'BLK0412',
            panchayatCode: 'PNC041203',
            districtName: 'Coimbatore',
            blockName: 'Thondamuthur',
            panchayatName: 'Jagirnaickenpalyam',
            sourceCompostUnit: 'JNP Compost',
            vermicompostUnit: 'JNPVERMI 01',
            transferDate: '13-11-2026',
            weightReceived: 25.0,
            receiptStatus: 'pending',
          ),
        ],
      );

      bloc = VermicompostOperationsBloc(
        getOperationsUseCase: GetVermicompostOperationsUseCase(fakeRepo),
        getCreateFormDataUseCase:
            GetVermicompostCreateFormDataUseCase(fakeRepo),
        createOperationUseCase: CreateVermicompostOperationUseCase(fakeRepo),
        updateOperationUseCase: UpdateVermicompostOperationUseCase(fakeRepo),
        confirmTransferUseCase: ConfirmVermicompostTransferUseCase(fakeRepo),
      );
    });

    tearDown(() {
      bloc.close();
    });

    test('Initial state is correct', () {
      expect(bloc.state.isLoading, false);
      expect(bloc.state.activeTab, 0);
      expect(bloc.state.operations.isEmpty, true);
    });

    test('Loads operations and transfers successfully', () async {
      bloc.add(const LoadVermicompostOperationsRequested());
      await expectLater(
        bloc.stream,
        emitsInOrder([
          predicate<VermicompostOperationsState>((s) => s.isLoading == true),
          predicate<VermicompostOperationsState>(
            (s) =>
                s.isLoading == false &&
                s.operations.length == 1 &&
                s.transfers.length == 1 &&
                s.summary.totalIncomingStock == 140.0,
          ),
        ]),
      );
    });

    test('Switches tabs between Transfers and Pit Cycles', () async {
      bloc.add(const VermicompostTabChanged(1));
      await expectLater(
        bloc.stream,
        emits(predicate<VermicompostOperationsState>((s) => s.activeTab == 1)),
      );
    });

    test('Confirms transfer and marks as confirmed', () async {
      bloc.add(const LoadVermicompostOperationsRequested());
      await bloc.stream.firstWhere((s) => !s.isLoading);

      bloc.add(const ConfirmTransferRequested(transferId: 1, isConfirmed: true));
      await expectLater(
        bloc.stream,
        emits(
          predicate<VermicompostOperationsState>(
            (s) =>
                s.transfers.first.isConfirmed == true &&
                s.successMessage != null,
          ),
        ),
      );
    });
  });
}
