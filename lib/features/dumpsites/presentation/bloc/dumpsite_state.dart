import 'package:equatable/equatable.dart';

import '../../domain/entities/dumpsite_cleaning_entity.dart';
import '../../domain/entities/dumpsite_entity.dart';
import '../../domain/entities/dumpsite_inspection_entity.dart';

class DumpsiteState extends Equatable {
  final bool isLoading;
  final bool isLoadingInspections;
  final bool isSubmitting;
  final List<DumpsiteCleaningEntity> cleanings;
  final List<DumpsiteInspectionEntity> inspections;
  final List<DumpsiteEntity> dumpsites;
  final String? errorMessage;
  final String? successMessage;

  const DumpsiteState({
    this.isLoading = false,
    this.isLoadingInspections = false,
    this.isSubmitting = false,
    this.cleanings = const [],
    this.inspections = const [],
    this.dumpsites = const [],
    this.errorMessage,
    this.successMessage,
  });

  DumpsiteState copyWith({
    bool? isLoading,
    bool? isLoadingInspections,
    bool? isSubmitting,
    List<DumpsiteCleaningEntity>? cleanings,
    List<DumpsiteInspectionEntity>? inspections,
    List<DumpsiteEntity>? dumpsites,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return DumpsiteState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingInspections: isLoadingInspections ?? this.isLoadingInspections,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      cleanings: cleanings ?? this.cleanings,
      inspections: inspections ?? this.inspections,
      dumpsites: dumpsites ?? this.dumpsites,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isLoadingInspections,
        isSubmitting,
        cleanings,
        inspections,
        dumpsites,
        errorMessage,
        successMessage,
      ];
}
