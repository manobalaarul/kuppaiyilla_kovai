import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../domain/entities/mcc_inspection_entity.dart';
import '../../domain/entities/mcc_inspection_form_data_entity.dart';
import '../../domain/usecases/mcc_inspections_usecases.dart';

// EVENTS
abstract class MccInspectionsEvent extends Equatable {
  const MccInspectionsEvent();

  @override
  List<Object?> get props => [];
}

class LoadMccInspectionsRequested extends MccInspectionsEvent {
  final int page;
  final bool refresh;
  final String? status;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? fromDate;
  final String? toDate;

  const LoadMccInspectionsRequested({
    this.page = 1,
    this.refresh = false,
    this.status,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.fromDate,
    this.toDate,
  });

  @override
  List<Object?> get props => [
        page,
        refresh,
        status,
        districtCode,
        blockCode,
        panchayatCode,
        fromDate,
        toDate,
      ];
}

class SearchMccInspectionsEvent extends MccInspectionsEvent {
  final String query;

  const SearchMccInspectionsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterMccInspectionsEvent extends MccInspectionsEvent {
  final String? status;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? fromDate;
  final String? toDate;

  const FilterMccInspectionsEvent({
    this.status,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.fromDate,
    this.toDate,
  });

  @override
  List<Object?> get props => [
        status,
        districtCode,
        blockCode,
        panchayatCode,
        fromDate,
        toDate,
      ];
}

class CreateMccInspectionEvent extends MccInspectionsEvent {
  final int mccUnitId;
  final String inspectionStatus;
  final String inspectionDate;
  final String? remarks;
  final File? photo;

  const CreateMccInspectionEvent({
    required this.mccUnitId,
    required this.inspectionStatus,
    required this.inspectionDate,
    this.remarks,
    this.photo,
  });

  @override
  List<Object?> get props => [
        mccUnitId,
        inspectionStatus,
        inspectionDate,
        remarks,
        photo,
      ];
}

class UpdateMccInspectionEvent extends MccInspectionsEvent {
  final int id;
  final int mccUnitId;
  final String inspectionStatus;
  final String inspectionDate;
  final String? remarks;
  final File? photo;

  const UpdateMccInspectionEvent({
    required this.id,
    required this.mccUnitId,
    required this.inspectionStatus,
    required this.inspectionDate,
    this.remarks,
    this.photo,
  });

  @override
  List<Object?> get props => [
        id,
        mccUnitId,
        inspectionStatus,
        inspectionDate,
        remarks,
        photo,
      ];
}

class DeleteMccInspectionEvent extends MccInspectionsEvent {
  final int id;

  const DeleteMccInspectionEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// STATE
class MccInspectionsState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final List<MccInspectionEntity> inspections;
  final List<MccInspectionEntity> filteredInspections;
  final MccInspectionSummaryEntity summary;
  final int total;
  final int currentPage;
  final int lastPage;
  final String? activeStatusFilter; // 'all', 'cleaned', 'needs_attention', 'not_cleaned'
  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;

  const MccInspectionsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.inspections = const [],
    this.filteredInspections = const [],
    this.summary = const MccInspectionSummaryEntity(),
    this.total = 0,
    this.currentPage = 1,
    this.lastPage = 1,
    this.activeStatusFilter = 'all',
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
  });

  MccInspectionsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<MccInspectionEntity>? inspections,
    List<MccInspectionEntity>? filteredInspections,
    MccInspectionSummaryEntity? summary,
    int? total,
    int? currentPage,
    int? lastPage,
    String? activeStatusFilter,
    String? searchQuery,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return MccInspectionsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      inspections: inspections ?? this.inspections,
      filteredInspections: filteredInspections ?? this.filteredInspections,
      summary: summary ?? this.summary,
      total: total ?? this.total,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      activeStatusFilter: activeStatusFilter ?? this.activeStatusFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        inspections,
        filteredInspections,
        summary,
        total,
        currentPage,
        lastPage,
        activeStatusFilter,
        searchQuery,
        errorMessage,
        successMessage,
      ];
}

// BLOC
class MccInspectionsBloc
    extends Bloc<MccInspectionsEvent, MccInspectionsState> {
  final GetMccInspectionsUseCase getInspectionsUseCase;
  final CreateMccInspectionUseCase createInspectionUseCase;
  final UpdateMccInspectionUseCase updateInspectionUseCase;
  final DeleteMccInspectionUseCase deleteInspectionUseCase;

  MccInspectionsBloc({
    required this.getInspectionsUseCase,
    required this.createInspectionUseCase,
    required this.updateInspectionUseCase,
    required this.deleteInspectionUseCase,
  }) : super(const MccInspectionsState()) {
    on<LoadMccInspectionsRequested>(_onLoadInspections);
    on<SearchMccInspectionsEvent>(_onSearchInspections);
    on<FilterMccInspectionsEvent>(_onFilterInspections);
    on<CreateMccInspectionEvent>(_onCreateInspection);
    on<UpdateMccInspectionEvent>(_onUpdateInspection);
    on<DeleteMccInspectionEvent>(_onDeleteInspection);
  }

  Future<void> _onLoadInspections(
    LoadMccInspectionsRequested event,
    Emitter<MccInspectionsState> emit,
  ) async {
    emit(state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccess: true,
    ));

    final result = await getInspectionsUseCase(
      page: event.page,
      status: event.status ?? state.activeStatusFilter,
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      fromDate: event.fromDate,
      toDate: event.toDate,
    );

    if (result is Success<MccInspectionListResponseEntity>) {
      final data = result.data;
      final filtered = _filterList(
        data.items,
        state.activeStatusFilter,
        state.searchQuery,
      );
      emit(state.copyWith(
        isLoading: false,
        inspections: data.items,
        filteredInspections: filtered,
        summary: data.summary,
        total: data.total,
        currentPage: data.currentPage,
        lastPage: data.lastPage,
      ));
    } else if (result is FailureResult<MccInspectionListResponseEntity>) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  void _onSearchInspections(
    SearchMccInspectionsEvent event,
    Emitter<MccInspectionsState> emit,
  ) {
    final query = event.query;
    final filtered = _filterList(
      state.inspections,
      state.activeStatusFilter,
      query,
    );
    emit(state.copyWith(
      searchQuery: query,
      filteredInspections: filtered,
    ));
  }

  void _onFilterInspections(
    FilterMccInspectionsEvent event,
    Emitter<MccInspectionsState> emit,
  ) {
    final status = event.status ?? state.activeStatusFilter;
    final filtered = _filterList(
      state.inspections,
      status,
      state.searchQuery,
    );
    emit(state.copyWith(
      activeStatusFilter: status,
      filteredInspections: filtered,
    ));
  }

  Future<void> _onCreateInspection(
    CreateMccInspectionEvent event,
    Emitter<MccInspectionsState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final result = await createInspectionUseCase(
      mccUnitId: event.mccUnitId,
      inspectionDate: event.inspectionDate,
      inspectionStatus: event.inspectionStatus,
      remarks: event.remarks,
      photo: event.photo,
    );

    if (result is Success<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        successMessage:
            result.data['message']?.toString() ?? 'MCC inspection created successfully',
      ));
      add(const LoadMccInspectionsRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  Future<void> _onUpdateInspection(
    UpdateMccInspectionEvent event,
    Emitter<MccInspectionsState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final result = await updateInspectionUseCase(
      id: event.id,
      mccUnitId: event.mccUnitId,
      inspectionDate: event.inspectionDate,
      inspectionStatus: event.inspectionStatus,
      remarks: event.remarks,
      photo: event.photo,
    );

    if (result is Success<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        successMessage:
            result.data['message']?.toString() ?? 'MCC inspection updated successfully',
      ));
      add(const LoadMccInspectionsRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  Future<void> _onDeleteInspection(
    DeleteMccInspectionEvent event,
    Emitter<MccInspectionsState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final result = await deleteInspectionUseCase(event.id);

    if (result is Success<bool>) {
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: 'MCC inspection deleted successfully',
      ));
      add(const LoadMccInspectionsRequested(refresh: true));
    } else if (result is FailureResult<bool>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  List<MccInspectionEntity> _filterList(
    List<MccInspectionEntity> list,
    String? status,
    String query,
  ) {
    var out = list;

    if (status != null && status != 'all') {
      out = out.where((i) {
        return i.inspectionStatus.toLowerCase() == status.toLowerCase();
      }).toList();
    }

    if (query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      out = out.where((i) {
        final unitName = i.mccUnit?.mccName.toLowerCase() ?? '';
        final unitCode = i.mccUnit?.mccUnitId.toLowerCase() ?? '';
        final dist = i.mccUnit?.districtName?.toLowerCase() ?? '';
        final blk = i.mccUnit?.blockName?.toLowerCase() ?? '';
        final pnc = i.mccUnit?.panchayatName?.toLowerCase() ?? '';
        final officer = i.officer?.name.toLowerCase() ?? '';
        final remarks = i.remarks?.toLowerCase() ?? '';
        final date = i.inspectionDate.toLowerCase();

        return unitName.contains(q) ||
            unitCode.contains(q) ||
            dist.contains(q) ||
            blk.contains(q) ||
            pnc.contains(q) ||
            officer.contains(q) ||
            remarks.contains(q) ||
            date.contains(q);
      }).toList();
    }

    return out;
  }
}
