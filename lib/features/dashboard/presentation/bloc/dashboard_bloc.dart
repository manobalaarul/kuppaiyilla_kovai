import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/dashboard_summary_model.dart';
import '../../domain/entities/area_progress_entity.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../domain/usecases/dashboard_usecases.dart';

// Events
abstract class DashboardEvent extends Equatable {
  const DashboardEvent();
  @override
  List<Object?> get props => [];
}

class LoadDashboardRequested extends DashboardEvent {}

class RefreshDashboardRequested extends DashboardEvent {}

class RecordCollectionRequested extends DashboardEvent {
  final String areaName;
  final double additionalKg;
  final String? photoProof;

  const RecordCollectionRequested({
    required this.areaName,
    required this.additionalKg,
    this.photoProof,
  });

  @override
  List<Object?> get props => [areaName, additionalKg, photoProof];
}

class FilterAreasEvent extends DashboardEvent {
  final String filterType; // 'all', 'completed', 'in_progress', 'low_kg'
  final String searchQuery;

  const FilterAreasEvent({this.filterType = 'all', this.searchQuery = ''});

  @override
  List<Object?> get props => [filterType, searchQuery];
}

// States
class DashboardState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;
  final List<AreaProgressEntity> allAreas;
  final List<AreaProgressEntity> filteredAreas;
  final String activeFilter;
  final String searchQuery;
  final DashboardSummaryModel? summary;

  const DashboardState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
    this.allAreas = const [],
    this.filteredAreas = const [],
    this.activeFilter = 'all',
    this.searchQuery = '',
    this.summary,
  });

  double get totalCollected =>
      allAreas.fold(0.0, (sum, a) => sum + a.collectedKg);
  double get totalTarget => allAreas.fold(0.0, (sum, a) => sum + a.targetKg);
  int get completedCount => allAreas.where((a) => a.isComplete).length;
  int get pendingCount => allAreas.length - completedCount;
  double get overallPercent =>
      totalTarget == 0 ? 0.0 : (totalCollected / totalTarget).clamp(0.0, 1.0);

  DashboardState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
    List<AreaProgressEntity>? allAreas,
    List<AreaProgressEntity>? filteredAreas,
    String? activeFilter,
    String? searchQuery,
    DashboardSummaryModel? summary,
    bool clearMessages = false,
  }) {
    return DashboardState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearMessages
          ? null
          : (successMessage ?? this.successMessage),
      allAreas: allAreas ?? this.allAreas,
      filteredAreas: filteredAreas ?? this.filteredAreas,
      activeFilter: activeFilter ?? this.activeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      summary: summary ?? this.summary,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSubmitting,
    errorMessage,
    successMessage,
    allAreas,
    filteredAreas,
    activeFilter,
    searchQuery,
    summary,
  ];
}

// Bloc
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetAreasProgressUseCase getAreasProgressUseCase;
  final RecordCollectionUseCase recordCollectionUseCase;
  final DashboardRepository dashboardRepository;

  DashboardBloc({
    required this.getAreasProgressUseCase,
    required this.recordCollectionUseCase,
    required this.dashboardRepository,
  }) : super(const DashboardState()) {
    on<LoadDashboardRequested>((event, emit) async {
      emit(state.copyWith(isLoading: true, clearMessages: true));
      final summaryRes = await dashboardRepository.getDashboardSummary();
      final result = await getAreasProgressUseCase();

      DashboardSummaryModel? summary = state.summary;
      summaryRes.when(success: (s) => summary = s, failure: (_) {});

      result.when(
        success: (areas) {
          emit(
            state.copyWith(
              isLoading: false,
              summary: summary,
              allAreas: areas,
              filteredAreas: _applyFilters(
                areas,
                state.activeFilter,
                state.searchQuery,
              ),
            ),
          );
        },
        failure: (f) => emit(
          state.copyWith(
            isLoading: false,
            summary: summary,
            errorMessage: f.message,
          ),
        ),
      );
    });

    on<RefreshDashboardRequested>((event, emit) async {
      final summaryRes = await dashboardRepository.getDashboardSummary();
      final result = await getAreasProgressUseCase();

      DashboardSummaryModel? summary = state.summary;
      summaryRes.when(success: (s) => summary = s, failure: (_) {});

      result.when(
        success: (areas) {
          emit(
            state.copyWith(
              summary: summary,
              allAreas: areas,
              filteredAreas: _applyFilters(
                areas,
                state.activeFilter,
                state.searchQuery,
              ),
            ),
          );
        },
        failure: (f) => emit(state.copyWith(errorMessage: f.message)),
      );
    });

    on<RecordCollectionRequested>((event, emit) async {
      emit(state.copyWith(isSubmitting: true, clearMessages: true));
      final result = await recordCollectionUseCase(
        areaName: event.areaName,
        additionalKg: event.additionalKg,
        proofPhotoPath: event.photoProof,
      );

      result.when(
        success: (updatedArea) {
          final updatedList = state.allAreas.map((a) {
            return a.areaName == updatedArea.areaName ? updatedArea : a;
          }).toList();

          emit(
            state.copyWith(
              isSubmitting: false,
              allAreas: updatedList,
              filteredAreas: _applyFilters(
                updatedList,
                state.activeFilter,
                state.searchQuery,
              ),
              successMessage: 'Progress uploaded successfully',
            ),
          );
        },
        failure: (f) =>
            emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      );
    });

    on<FilterAreasEvent>((event, emit) {
      emit(
        state.copyWith(
          activeFilter: event.filterType,
          searchQuery: event.searchQuery,
          filteredAreas: _applyFilters(
            state.allAreas,
            event.filterType,
            event.searchQuery,
          ),
        ),
      );
    });
  }

  static List<AreaProgressEntity> _applyFilters(
    List<AreaProgressEntity> list,
    String filter,
    String query,
  ) {
    var result = list;

    if (query.trim().isNotEmpty) {
      final q = query.toLowerCase().trim();
      result = result
          .where(
            (a) =>
                a.areaName.toLowerCase().contains(q) ||
                a.wardNo.toLowerCase().contains(q),
          )
          .toList();
    }

    switch (filter) {
      case 'completed':
        return result.where((a) => a.isComplete).toList();
      case 'in_progress':
        return result.where((a) => !a.isComplete).toList();
      case 'low_kg':
        return result.where((a) => a.percent < 0.5).toList();
      case 'all':
      default:
        return result;
    }
  }
}
