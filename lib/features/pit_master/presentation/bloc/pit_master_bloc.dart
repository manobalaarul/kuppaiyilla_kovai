import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../domain/entities/pit_entity.dart';
import '../../domain/usecases/pit_master_usecases.dart';

// EVENTS
abstract class PitMasterEvent extends Equatable {
  const PitMasterEvent();
  @override
  List<Object?> get props => [];
}

class LoadPitsRequested extends PitMasterEvent {
  final int? mccUnitId;
  final int? vermicompostUnitId;
  final bool isVermicompost;
  final bool refresh;

  const LoadPitsRequested({
    this.mccUnitId,
    this.vermicompostUnitId,
    this.isVermicompost = false,
    this.refresh = false,
  });

  @override
  List<Object?> get props => [
        mccUnitId,
        vermicompostUnitId,
        isVermicompost,
        refresh,
      ];
}

class SelectBatchFilterEvent extends PitMasterEvent {
  final int? batch; // null = all, 1 = batch 1, 2 = batch 2
  const SelectBatchFilterEvent(this.batch);
  @override
  List<Object?> get props => [batch];
}

class SelectStatusFilterEvent extends PitMasterEvent {
  final String status; // 'ALL', 'CAN_FILL', 'FILLING', 'UNTOUCHABLE', 'HARVEST_READY'
  const SelectStatusFilterEvent(this.status);
  @override
  List<Object?> get props => [status];
}

class SearchPitsEvent extends PitMasterEvent {
  final String query;
  const SearchPitsEvent(this.query);
  @override
  List<Object?> get props => [query];
}

class LoadPitDetailRequested extends PitMasterEvent {
  final int pitId;
  final bool isVermicompost;

  const LoadPitDetailRequested(
    this.pitId, {
    this.isVermicompost = false,
  });

  @override
  List<Object?> get props => [pitId, isVermicompost];
}

// STATE
class PitMasterState extends Equatable {
  final bool isLoading;
  final bool isLoadingDetail;
  final List<PitEntity> allPits;
  final List<PitEntity> filteredPits;
  final int? selectedMccUnitId;
  final int? selectedVermicompostUnitId;
  final bool isVermicompost;
  final int? selectedBatch; // null = all, 1 or 2
  final String selectedStatusFilter; // 'ALL', 'CAN_FILL', etc.
  final String searchQuery;
  final PitEntity? selectedPitDetail;
  final String? errorMessage;
  final String? successMessage;

  const PitMasterState({
    this.isLoading = false,
    this.isLoadingDetail = false,
    this.allPits = const [],
    this.filteredPits = const [],
    this.selectedMccUnitId,
    this.selectedVermicompostUnitId,
    this.isVermicompost = false,
    this.selectedBatch,
    this.selectedStatusFilter = 'ALL',
    this.searchQuery = '',
    this.selectedPitDetail,
    this.errorMessage,
    this.successMessage,
  });

  int get totalPits => allPits.length;
  int get readyToFillCount =>
      allPits.where((p) => p.cycleStatus.canFill).length;
  int get activeTurnsCount =>
      allPits.where((p) => p.cycleStatus.isActiveTurn).length;
  int get untouchableCount =>
      allPits.where((p) => p.cycleStatus.isUntouchable).length;
  int get harvestReadyCount =>
      allPits.where((p) => p.cycleStatus.isHarvestReady).length;

  List<PitEntity> get batch1Pits =>
      allPits.where((p) => p.cycleStatus.batch == 1).toList();
  List<PitEntity> get batch2Pits =>
      allPits.where((p) => p.cycleStatus.batch == 2).toList();

  PitMasterState copyWith({
    bool? isLoading,
    bool? isLoadingDetail,
    List<PitEntity>? allPits,
    List<PitEntity>? filteredPits,
    int? selectedMccUnitId,
    int? selectedVermicompostUnitId,
    bool? isVermicompost,
    int? selectedBatch,
    bool clearBatch = false,
    String? selectedStatusFilter,
    String? searchQuery,
    PitEntity? selectedPitDetail,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
    bool clearDetail = false,
  }) {
    return PitMasterState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingDetail: isLoadingDetail ?? this.isLoadingDetail,
      allPits: allPits ?? this.allPits,
      filteredPits: filteredPits ?? this.filteredPits,
      selectedMccUnitId: selectedMccUnitId ?? this.selectedMccUnitId,
      selectedVermicompostUnitId:
          selectedVermicompostUnitId ?? this.selectedVermicompostUnitId,
      isVermicompost: isVermicompost ?? this.isVermicompost,
      selectedBatch: clearBatch ? null : (selectedBatch ?? this.selectedBatch),
      selectedStatusFilter:
          selectedStatusFilter ?? this.selectedStatusFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedPitDetail:
          clearDetail ? null : (selectedPitDetail ?? this.selectedPitDetail),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isLoadingDetail,
        allPits,
        filteredPits,
        selectedMccUnitId,
        selectedVermicompostUnitId,
        isVermicompost,
        selectedBatch,
        selectedStatusFilter,
        searchQuery,
        selectedPitDetail,
        errorMessage,
        successMessage,
      ];
}

// BLOC
class PitMasterBloc extends Bloc<PitMasterEvent, PitMasterState> {
  final GetPitsUseCase getPitsUseCase;
  final GetPitDetailUseCase getPitDetailUseCase;

  PitMasterBloc({
    required this.getPitsUseCase,
    required this.getPitDetailUseCase,
  }) : super(const PitMasterState()) {
    on<LoadPitsRequested>(_onLoadPits);
    on<SelectBatchFilterEvent>(_onSelectBatch);
    on<SelectStatusFilterEvent>(_onSelectStatus);
    on<SearchPitsEvent>(_onSearchPits);
    on<LoadPitDetailRequested>(_onLoadPitDetail);
  }

  Future<void> _onLoadPits(
    LoadPitsRequested event,
    Emitter<PitMasterState> emit,
  ) async {
    final isVermi = event.isVermicompost || event.vermicompostUnitId != null;
    final mccId = isVermi ? null : (event.mccUnitId ?? state.selectedMccUnitId);
    final vermiId = isVermi
        ? (event.vermicompostUnitId ?? state.selectedVermicompostUnitId)
        : null;

    emit(state.copyWith(
      isLoading: true,
      selectedMccUnitId: mccId,
      selectedVermicompostUnitId: vermiId,
      isVermicompost: isVermi,
      clearError: true,
    ));

    final result = await getPitsUseCase(
      mccUnitId: mccId,
      vermicompostUnitId: vermiId,
      isVermicompost: isVermi,
    );

    if (result is Success<List<PitEntity>>) {
      final pits = result.data;
      final filtered = _applyFilters(
        pits: pits,
        batch: state.selectedBatch,
        status: state.selectedStatusFilter,
        query: state.searchQuery,
      );

      emit(state.copyWith(
        isLoading: false,
        allPits: pits,
        filteredPits: filtered,
      ));
    } else if (result is FailureResult<List<PitEntity>>) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  void _onSelectBatch(
    SelectBatchFilterEvent event,
    Emitter<PitMasterState> emit,
  ) {
    final batch = event.batch;
    final filtered = _applyFilters(
      pits: state.allPits,
      batch: batch,
      status: state.selectedStatusFilter,
      query: state.searchQuery,
    );
    emit(state.copyWith(
      selectedBatch: batch,
      clearBatch: batch == null,
      filteredPits: filtered,
    ));
  }

  void _onSelectStatus(
    SelectStatusFilterEvent event,
    Emitter<PitMasterState> emit,
  ) {
    final status = event.status;
    final filtered = _applyFilters(
      pits: state.allPits,
      batch: state.selectedBatch,
      status: status,
      query: state.searchQuery,
    );
    emit(state.copyWith(
      selectedStatusFilter: status,
      filteredPits: filtered,
    ));
  }

  void _onSearchPits(
    SearchPitsEvent event,
    Emitter<PitMasterState> emit,
  ) {
    final q = event.query;
    final filtered = _applyFilters(
      pits: state.allPits,
      batch: state.selectedBatch,
      status: state.selectedStatusFilter,
      query: q,
    );
    emit(state.copyWith(
      searchQuery: q,
      filteredPits: filtered,
    ));
  }

  Future<void> _onLoadPitDetail(
    LoadPitDetailRequested event,
    Emitter<PitMasterState> emit,
  ) async {
    emit(state.copyWith(
      isLoadingDetail: true,
      clearDetail: true,
      clearError: true,
    ));

    final result = await getPitDetailUseCase(
      event.pitId,
      isVermicompost: event.isVermicompost || state.isVermicompost,
    );

    if (result is Success<PitEntity>) {
      emit(state.copyWith(
        isLoadingDetail: false,
        selectedPitDetail: result.data,
      ));
    } else if (result is FailureResult<PitEntity>) {
      emit(state.copyWith(
        isLoadingDetail: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  List<PitEntity> _applyFilters({
    required List<PitEntity> pits,
    required int? batch,
    required String status,
    required String query,
  }) {
    var list = pits;

    // Filter by Batch (if applicable, e.g. MCC has batches 1 & 2)
    if (batch != null) {
      list = list.where((p) => p.cycleStatus.batch == batch).toList();
    }

    // Filter by Status
    if (status != 'ALL') {
      switch (status) {
        case 'CAN_FILL':
          list = list.where((p) => p.cycleStatus.canFill).toList();
          break;
        case 'FILLING':
          list = list.where((p) => p.status.toLowerCase() == 'filling').toList();
          break;
        case 'UNTOUCHABLE':
          list = list.where((p) => p.cycleStatus.isUntouchable).toList();
          break;
        case 'HARVEST_READY':
          list = list.where((p) => p.cycleStatus.isHarvestReady).toList();
          break;
      }
    }

    // Filter by Search Query
    if (query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      list = list.where((p) {
        final pitNumStr = 'pit ${p.pitNumber}'.toLowerCase();
        final unitName = p.mccUnit?.name.toLowerCase() ?? '';
        final statusLabel = p.cycleStatus.statusLabel.toLowerCase();
        return pitNumStr.contains(q) ||
            p.pitNumber.toString().contains(q) ||
            unitName.contains(q) ||
            statusLabel.contains(q);
      }).toList();
    }

    return list;
  }
}
