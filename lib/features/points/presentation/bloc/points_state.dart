import 'package:equatable/equatable.dart';

import '../../domain/entities/points_entity.dart';

class PointsState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final PointsTodayStatus? todayStatus;
  final PointsSummaryData? summary;
  final PointsHistoryData? history;
  final String? errorMessage;
  final String? successMessage;

  const PointsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.todayStatus,
    this.summary,
    this.history,
    this.errorMessage,
    this.successMessage,
  });

  PointsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    PointsTodayStatus? todayStatus,
    PointsSummaryData? summary,
    PointsHistoryData? history,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return PointsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      todayStatus: todayStatus ?? this.todayStatus,
      summary: summary ?? this.summary,
      history: history ?? this.history,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        todayStatus,
        summary,
        history,
        errorMessage,
        successMessage,
      ];
}
