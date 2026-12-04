import 'package:equatable/equatable.dart';

import '../../domain/entities/attendance_entity.dart';

class AttendanceState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final AttendanceTodayData? todayData;
  final AttendanceUsersData? usersData;
  final String? errorMessage;
  final String? successMessage;

  const AttendanceState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.todayData,
    this.usersData,
    this.errorMessage,
    this.successMessage,
  });

  AttendanceState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    AttendanceTodayData? todayData,
    AttendanceUsersData? usersData,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return AttendanceState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      todayData: todayData ?? this.todayData,
      usersData: usersData ?? this.usersData,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        todayData,
        usersData,
        errorMessage,
        successMessage,
      ];
}
