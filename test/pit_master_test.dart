import 'package:flutter_test/flutter_test.dart';
import 'package:mcc_monitoring/core/network/result.dart';
import 'package:mcc_monitoring/features/pit_master/domain/entities/pit_entity.dart';
import 'package:mcc_monitoring/features/pit_master/domain/repositories/pit_master_repository.dart';
import 'package:mcc_monitoring/features/pit_master/domain/usecases/pit_master_usecases.dart';
import 'package:mcc_monitoring/features/pit_master/presentation/bloc/pit_master_bloc.dart';

class FakePitMasterRepository implements PitMasterRepository {
  final List<PitEntity> pits;
  FakePitMasterRepository(this.pits);

  @override
  Future<Result<List<PitEntity>>> getPits({
    int? mccUnitId,
    int? vermicompostUnitId,
    bool isVermicompost = false,
    int page = 1,
  }) async =>
      Success(pits);

  @override
  Future<Result<PitEntity>> getPitDetail(
    int pitId, {
    bool isVermicompost = false,
  }) async {
    final pit = pits.firstWhere(
      (p) => p.id == pitId,
      orElse: () => pits.first,
    );
    return Success(pit);
  }
}

void main() {
  group('PitEntity & CycleStatus Tests', () {
    final samplePitJson = {
      'id': 45,
      'mcc_unit_id': 3,
      'pit_number': 1,
      'status': 'filling',
      'is_active': true,
      'mcc_unit': {
        'id': 3,
        'name': 'test mcc name',
        'unit_id': 'MCC-002',
        'district_code': 'TN04',
        'district_name': 'Coimbatore',
        'block_code': 'BLK0401',
        'block_name': 'Anaimalai',
        'panchayat_code': 'PNC040101',
        'panchayat_name': 'Angalakurichi',
      },
      'created_at': '2026-11-03 17:27:06',
      'updated_at': '2026-11-05 12:18:07',
      'cycle_status': {
        'pit_number': 1,
        'batch': 1,
        'can_fill': false,
        'is_active_turn': false,
        'fill_count': 1,
        'max_fills': 3,
        'total_cycle_days': 42,
        'cycle_start_date': '2026-11-05',
        'last_fill_date': '2026-11-05',
        'next_allowed_date': null,
        'is_untouchable': false,
        'untouchable_until': '2026-12-17',
        'is_harvest_ready': false,
        'total_weight': 50,
        'waste_taken_kg': 0,
        'waste_taken_date': null,
        'cycle_day': 10,
        'reason':
            'Pit 1 has completed Fill 1 of 3. Waiting for other pits in Batch 1 to complete their turn.',
        'status_label': 'Fill 1/3 Done — Waiting for Batch',
        'status_badge_class': 'badge bg-secondary',
        'fills': [
          {
            'operation_id': 123,
            'date': '2026-11-05',
            'weight': 50,
            'fill_number': 1,
          }
        ],
      },
    };

    final sampleReadyPitJson = {
      'id': 46,
      'mcc_unit_id': 3,
      'pit_number': 2,
      'status': 'empty',
      'is_active': true,
      'mcc_unit': {
        'id': 3,
        'name': 'test mcc name',
        'unit_id': 'MCC-002',
        'district_code': 'TN04',
        'district_name': 'Coimbatore',
        'block_code': 'BLK0401',
        'block_name': 'Anaimalai',
        'panchayat_code': 'PNC040101',
        'panchayat_name': 'Angalakurichi',
      },
      'created_at': '2026-11-03 17:27:06',
      'updated_at': '2026-11-03 17:27:06',
      'cycle_status': {
        'pit_number': 2,
        'batch': 1,
        'can_fill': true,
        'is_active_turn': true,
        'fill_count': 0,
        'max_fills': 3,
        'total_cycle_days': 42,
        'cycle_start_date': null,
        'last_fill_date': null,
        'next_allowed_date': '2026-11-14',
        'is_untouchable': false,
        'untouchable_until': null,
        'is_harvest_ready': false,
        'total_weight': 0,
        'waste_taken_kg': 0,
        'waste_taken_date': null,
        'cycle_day': 1,
        'reason': null,
        'status_label': 'Ready for Fill 1 of 3',
        'status_badge_class': 'badge bg-success',
        'fills': [],
      },
    };

    test('Parses Pit 1 with cycle status and fills correctly', () {
      final pit = PitEntity.fromJson(samplePitJson);
      expect(pit.id, 45);
      expect(pit.pitNumber, 1);
      expect(pit.mccUnitId, 3);
      expect(pit.mccUnit?.name, 'test mcc name');
      expect(pit.cycleStatus.batch, 1);
      expect(pit.cycleStatus.canFill, false);
      expect(pit.cycleStatus.fillCount, 1);
      expect(pit.cycleStatus.totalWeight, 50.0);
      expect(pit.cycleStatus.fills.length, 1);
      expect(pit.cycleStatus.fills.first.operationId, 123);
    });

    test('Parses Pit 2 with can_fill=true correctly', () {
      final pit = PitEntity.fromJson(sampleReadyPitJson);
      expect(pit.id, 46);
      expect(pit.pitNumber, 2);
      expect(pit.cycleStatus.canFill, true);
      expect(pit.cycleStatus.isActiveTurn, true);
      expect(pit.cycleStatus.statusLabel, 'Ready for Fill 1 of 3');
    });

    test('PitMasterBloc filters by batch and can_fill status', () async {
      final pit1 = PitEntity.fromJson(samplePitJson);
      final pit2 = PitEntity.fromJson(sampleReadyPitJson);

      final fakeRepo = FakePitMasterRepository([pit1, pit2]);
      final bloc = PitMasterBloc(
        getPitsUseCase: GetPitsUseCase(fakeRepo),
        getPitDetailUseCase: GetPitDetailUseCase(fakeRepo),
      );

      bloc.add(const LoadPitsRequested());
      await Future.delayed(const Duration(milliseconds: 100));

      expect(bloc.state.allPits.length, 2);
      expect(bloc.state.readyToFillCount, 1);

      // Filter by CAN_FILL
      bloc.add(const SelectStatusFilterEvent('CAN_FILL'));
      await Future.delayed(const Duration(milliseconds: 50));
      expect(bloc.state.filteredPits.length, 1);
      expect(bloc.state.filteredPits.first.pitNumber, 2);

      await bloc.close();
    });
  });
}
