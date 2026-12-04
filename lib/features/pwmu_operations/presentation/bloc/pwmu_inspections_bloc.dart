import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../domain/entities/pwmu_inspection_entity.dart';
import '../../domain/entities/pwmu_inspection_form_data_entity.dart';
import '../../domain/usecases/pwmu_inspections_usecases.dart';

// EVENTS
abstract class PwmuInspectionsEvent extends Equatable {
  const PwmuInspectionsEvent();

  @override
  List<Object?> get props => [];
}

class LoadPwmuInspectionsRequested extends PwmuInspectionsEvent {
  final int page;
  final bool refresh;
  final String? status;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? fromDate;
  final String? toDate;

  const LoadPwmuInspectionsRequested({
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

class SearchPwmuInspectionsEvent extends PwmuInspectionsEvent {
  final String query;

  const SearchPwmuInspectionsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterPwmuInspectionsEvent extends PwmuInspectionsEvent {
  final String? status;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? fromDate;
  final String? toDate;

  const FilterPwmuInspectionsEvent({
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

class LoadPwmuInspectionFormDataRequested extends PwmuInspectionsEvent {
  const LoadPwmuInspectionFormDataRequested();
}

class CreatePwmuInspectionEvent extends PwmuInspectionsEvent {
  final int pwmuUnitId;
  final String inspectionStatus;
  final String inspectionDate;
  final String? remarks;
  final File? photo;

  const CreatePwmuInspectionEvent({
    required this.pwmuUnitId,
    required this.inspectionStatus,
    required this.inspectionDate,
    this.remarks,
    this.photo,
  });

  @override
  List<Object?> get props => [
        pwmuUnitId,
        inspectionStatus,
        inspectionDate,
        remarks,
        photo,
      ];
}

class UpdatePwmuInspectionEvent extends PwmuInspectionsEvent {
  final int id;
  final int pwmuUnitId;
  final String inspectionStatus;
  final String inspectionDate;
  final String? remarks;
  final File? photo;

  const UpdatePwmuInspectionEvent({
    required this.id,
    required this.pwmuUnitId,
    required this.inspectionStatus,
    required this.inspectionDate,
    this.remarks,
    this.photo,
  });

  @override
  List<Object?> get props => [
        id,
        pwmuUnitId,
        inspectionStatus,
        inspectionDate,
        remarks,
        photo,
      ];
}

class DeletePwmuInspectionEvent extends PwmuInspectionsEvent {
  final int id;

  const DeletePwmuInspectionEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// STATES
abstract class PwmuInspectionsState extends Equatable {
  const PwmuInspectionsState();

  @override
  List<Object?> get props => [];
}

class PwmuInspectionsInitial extends PwmuInspectionsState {}

class PwmuInspectionsLoading extends PwmuInspectionsState {}

class PwmuInspectionsLoaded extends PwmuInspectionsState {
  final List<PwmuInspectionEntity> allInspections;
  final List<PwmuInspectionEntity> filteredInspections;
  final PwmuInspectionSummaryEntity summary;
  final int total;
  final int currentPage;
  final int lastPage;
  final String searchQuery;
  final String? selectedStatus;
  final String? selectedDistrictCode;
  final String? selectedBlockCode;
  final String? selectedPanchayatCode;
  final String? fromDate;
  final String? toDate;
  final bool isLoading;

  const PwmuInspectionsLoaded({
    required this.allInspections,
    required this.filteredInspections,
    this.summary = const PwmuInspectionSummaryEntity(),
    this.total = 0,
    this.currentPage = 1,
    this.lastPage = 1,
    this.searchQuery = '',
    this.selectedStatus,
    this.selectedDistrictCode,
    this.selectedBlockCode,
    this.selectedPanchayatCode,
    this.fromDate,
    this.toDate,
    this.isLoading = false,
  });

  PwmuInspectionsLoaded copyWith({
    List<PwmuInspectionEntity>? allInspections,
    List<PwmuInspectionEntity>? filteredInspections,
    PwmuInspectionSummaryEntity? summary,
    int? total,
    int? currentPage,
    int? lastPage,
    String? searchQuery,
    String? selectedStatus,
    String? selectedDistrictCode,
    String? selectedBlockCode,
    String? selectedPanchayatCode,
    String? fromDate,
    String? toDate,
    bool? isLoading,
  }) {
    return PwmuInspectionsLoaded(
      allInspections: allInspections ?? this.allInspections,
      filteredInspections: filteredInspections ?? this.filteredInspections,
      summary: summary ?? this.summary,
      total: total ?? this.total,
      currentPage: currentPage ?? this.currentPage,
      lastPage: lastPage ?? this.lastPage,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      selectedDistrictCode: selectedDistrictCode ?? this.selectedDistrictCode,
      selectedBlockCode: selectedBlockCode ?? this.selectedBlockCode,
      selectedPanchayatCode:
          selectedPanchayatCode ?? this.selectedPanchayatCode,
      fromDate: fromDate ?? this.fromDate,
      toDate: toDate ?? this.toDate,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        allInspections,
        filteredInspections,
        summary,
        total,
        currentPage,
        lastPage,
        searchQuery,
        selectedStatus,
        selectedDistrictCode,
        selectedBlockCode,
        selectedPanchayatCode,
        fromDate,
        toDate,
        isLoading,
      ];
}

class PwmuInspectionsError extends PwmuInspectionsState {
  final String message;

  const PwmuInspectionsError(this.message);

  @override
  List<Object?> get props => [message];
}

class PwmuInspectionOperationSuccess extends PwmuInspectionsState {
  final String message;

  const PwmuInspectionOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class PwmuInspectionOperationFailure extends PwmuInspectionsState {
  final String message;

  const PwmuInspectionOperationFailure(this.message);

  @override
  List<Object?> get props => [message];
}

// BLOC
class PwmuInspectionsBloc
    extends Bloc<PwmuInspectionsEvent, PwmuInspectionsState> {
  final GetPwmuInspectionsUseCase getPwmuInspections;
  final GetPwmuInspectionFormDataUseCase getPwmuInspectionFormData;
  final CreatePwmuInspectionUseCase createPwmuInspection;
  final UpdatePwmuInspectionUseCase updatePwmuInspection;
  final DeletePwmuInspectionUseCase deletePwmuInspection;

  PwmuInspectionsBloc({
    required this.getPwmuInspections,
    required this.getPwmuInspectionFormData,
    required this.createPwmuInspection,
    required this.updatePwmuInspection,
    required this.deletePwmuInspection,
  }) : super(PwmuInspectionsInitial()) {
    on<LoadPwmuInspectionsRequested>(_onLoadInspections);
    on<SearchPwmuInspectionsEvent>(_onSearch);
    on<FilterPwmuInspectionsEvent>(_onFilter);
    on<CreatePwmuInspectionEvent>(_onCreateInspection);
    on<UpdatePwmuInspectionEvent>(_onUpdateInspection);
    on<DeletePwmuInspectionEvent>(_onDeleteInspection);
  }

  Future<void> _onLoadInspections(
    LoadPwmuInspectionsRequested event,
    Emitter<PwmuInspectionsState> emit,
  ) async {
    if (state is! PwmuInspectionsLoaded || event.refresh) {
      emit(PwmuInspectionsLoading());
    }

    final res = await getPwmuInspections(
      page: event.page,
      status: event.status,
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      fromDate: event.fromDate,
      toDate: event.toDate,
    );

    if (res is Success<PwmuInspectionListResponseEntity>) {
      final data = res.data;
      emit(
        PwmuInspectionsLoaded(
          allInspections: data.items,
          filteredInspections: data.items,
          summary: data.summary,
          total: data.total,
          currentPage: data.currentPage,
          lastPage: data.lastPage,
          selectedStatus: event.status,
          selectedDistrictCode: event.districtCode,
          selectedBlockCode: event.blockCode,
          selectedPanchayatCode: event.panchayatCode,
          fromDate: event.fromDate,
          toDate: event.toDate,
          isLoading: false,
        ),
      );
    } else if (res is FailureResult<PwmuInspectionListResponseEntity>) {
      emit(PwmuInspectionsError(res.failure.message));
    }
  }

  void _onSearch(
    SearchPwmuInspectionsEvent event,
    Emitter<PwmuInspectionsState> emit,
  ) {
    if (state is PwmuInspectionsLoaded) {
      final current = state as PwmuInspectionsLoaded;
      final q = event.query.trim().toLowerCase();

      final filtered = current.allInspections.where((item) {
        if (q.isEmpty) return true;

        final unitName = item.pwmuUnit?.pwmuName.toLowerCase() ?? '';
        final unitId = item.pwmuUnit?.pwmuUnitId.toLowerCase() ?? '';
        final blockName = item.pwmuUnit?.blockName?.toLowerCase() ?? '';
        final panchayatName =
            item.pwmuUnit?.panchayatName?.toLowerCase() ?? '';
        final officerName = item.officer?.name.toLowerCase() ?? '';
        final statusLabel =
            item.inspectionStatusLabel?.toLowerCase() ?? '';
        final status = item.inspectionStatus.toLowerCase();
        final remarks = item.remarks?.toLowerCase() ?? '';

        return unitName.contains(q) ||
            unitId.contains(q) ||
            blockName.contains(q) ||
            panchayatName.contains(q) ||
            officerName.contains(q) ||
            statusLabel.contains(q) ||
            status.contains(q) ||
            remarks.contains(q);
      }).toList();

      emit(current.copyWith(
        searchQuery: event.query,
        filteredInspections: filtered,
      ));
    }
  }

  Future<void> _onFilter(
    FilterPwmuInspectionsEvent event,
    Emitter<PwmuInspectionsState> emit,
  ) async {
    add(
      LoadPwmuInspectionsRequested(
        refresh: true,
        status: event.status,
        districtCode: event.districtCode,
        blockCode: event.blockCode,
        panchayatCode: event.panchayatCode,
        fromDate: event.fromDate,
        toDate: event.toDate,
      ),
    );
  }

  Future<void> _onCreateInspection(
    CreatePwmuInspectionEvent event,
    Emitter<PwmuInspectionsState> emit,
  ) async {
    final res = await createPwmuInspection(
      pwmuUnitId: event.pwmuUnitId,
      inspectionStatus: event.inspectionStatus,
      inspectionDate: event.inspectionDate,
      remarks: event.remarks,
      photo: event.photo,
    );

    if (res is Success<Map<String, dynamic>>) {
      final msg = res.data['message']?.toString() ??
          'Inspection created successfully';
      emit(PwmuInspectionOperationSuccess(msg));
      add(const LoadPwmuInspectionsRequested(refresh: true));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(PwmuInspectionOperationFailure(res.failure.message));
    }
  }

  Future<void> _onUpdateInspection(
    UpdatePwmuInspectionEvent event,
    Emitter<PwmuInspectionsState> emit,
  ) async {
    final res = await updatePwmuInspection(
      id: event.id,
      pwmuUnitId: event.pwmuUnitId,
      inspectionStatus: event.inspectionStatus,
      inspectionDate: event.inspectionDate,
      remarks: event.remarks,
      photo: event.photo,
    );

    if (res is Success<Map<String, dynamic>>) {
      final msg = res.data['message']?.toString() ??
          'Inspection updated successfully';
      emit(PwmuInspectionOperationSuccess(msg));
      add(const LoadPwmuInspectionsRequested(refresh: true));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(PwmuInspectionOperationFailure(res.failure.message));
    }
  }

  Future<void> _onDeleteInspection(
    DeletePwmuInspectionEvent event,
    Emitter<PwmuInspectionsState> emit,
  ) async {
    final res = await deletePwmuInspection(event.id);

    if (res is Success<Map<String, dynamic>>) {
      final msg = res.data['message']?.toString() ??
          'Inspection deleted successfully';
      emit(PwmuInspectionOperationSuccess(msg));
      add(const LoadPwmuInspectionsRequested(refresh: true));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(PwmuInspectionOperationFailure(res.failure.message));
    }
  }
}
