import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../domain/entities/points_entity.dart';
import '../../domain/repositories/points_repository.dart';
import 'points_event.dart';
import 'points_state.dart';

class PointsBloc extends Bloc<PointsEvent, PointsState> {
  final PointsRepository repository;

  PointsBloc({required this.repository}) : super(const PointsState()) {
    on<LoadPointsOverviewRequested>(_onLoadOverview);
    on<AddBonusPointsRequested>(_onAddPoints);
  }

  Future<void> _onLoadOverview(
    LoadPointsOverviewRequested event,
    Emitter<PointsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    final results = await Future.wait([
      repository.getTodayPoints(),
      repository.getPointsSummary(),
      repository.getPointsHistory(),
    ]);

    final todayRes = results[0] as Result<PointsTodayStatus>;
    final summaryRes = results[1] as Result<PointsSummaryData>;
    final historyRes = results[2] as Result<PointsHistoryData>;

    emit(state.copyWith(
      isLoading: false,
      todayStatus: todayRes is Success<PointsTodayStatus>
          ? todayRes.data
          : state.todayStatus,
      summary: summaryRes is Success<PointsSummaryData>
          ? summaryRes.data
          : state.summary,
      history: historyRes is Success<PointsHistoryData>
          ? historyRes.data
          : state.history,
    ));
  }

  Future<void> _onAddPoints(
    AddBonusPointsRequested event,
    Emitter<PointsState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final res = await repository.addPoints(
      latitude: event.latitude,
      longitude: event.longitude,
      remarks: event.remarks,
      attendanceDate: event.attendanceDate,
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      image: event.image,
    );

    if (res is Success<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: res.data['message']?.toString() ??
            'Bonus points recorded successfully!',
      ));
      add(const LoadPointsOverviewRequested());
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: res.failure.message,
      ));
    }
  }
}
