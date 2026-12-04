import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../domain/entities/attendance_entity.dart';
import '../../domain/repositories/attendance_repository.dart';
import 'attendance_event.dart';
import 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceRepository repository;

  AttendanceBloc({required this.repository}) : super(const AttendanceState()) {
    on<LoadAttendanceDataRequested>(_onLoadData);
    on<SubmitAttendanceRequested>(_onSubmitAttendance);
  }

  Future<void> _onLoadData(
    LoadAttendanceDataRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    final results = await Future.wait([
      repository.getTodayAttendance(
        districtCode: event.districtCode,
        blockCode: event.blockCode,
        panchayatCode: event.panchayatCode,
      ),
      repository.getAttendanceUsers(
        districtCode: event.districtCode,
        blockCode: event.blockCode,
        panchayatCode: event.panchayatCode,
      ),
    ]);

    final todayRes = results[0] as Result<AttendanceTodayData>;
    final usersRes = results[1] as Result<AttendanceUsersData>;

    AttendanceTodayData? todayData = state.todayData;
    AttendanceUsersData? usersData = state.usersData;
    String? err;

    if (todayRes is Success<AttendanceTodayData>) {
      todayData = todayRes.data;
    } else if (todayRes is FailureResult<AttendanceTodayData>) {
      err = todayRes.failure.message;
    }

    if (usersRes is Success<AttendanceUsersData>) {
      usersData = usersRes.data;
    } else if (usersRes is FailureResult<AttendanceUsersData>) {
      err ??= usersRes.failure.message;
    }

    emit(state.copyWith(
      isLoading: false,
      todayData: todayData,
      usersData: usersData,
      errorMessage: err,
    ));
  }

  Future<void> _onSubmitAttendance(
    SubmitAttendanceRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final res = await repository.createAttendance(
      userIds: event.userIds,
      image: event.image,
      latitude: event.latitude,
      longitude: event.longitude,
      remarks: event.remarks,
    );

    if (res is Success<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: res.data['message']?.toString() ??
            'Attendance recorded successfully!',
      ));
      add(const LoadAttendanceDataRequested());
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: res.failure.message,
      ));
    }
  }
}
