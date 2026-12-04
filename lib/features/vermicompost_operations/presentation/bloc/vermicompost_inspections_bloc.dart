import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../domain/entities/vermicompost_inspection_entity.dart';
import '../../domain/entities/vermicompost_inspection_form_data_entity.dart';
import '../../domain/usecases/vermicompost_inspections_usecases.dart';

// EVENTS
abstract class VermicompostInspectionsEvent extends Equatable {
  const VermicompostInspectionsEvent();

  @override
  List<Object?> get props => [];
}

class LoadVermicompostInspectionsRequested
    extends VermicompostInspectionsEvent {
  final int page;
  final bool refresh;
  final String? status;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? fromDate;
  final String? toDate;

  const LoadVermicompostInspectionsRequested({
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

class SearchVermicompostInspectionsEvent extends VermicompostInspectionsEvent {
  final String query;

  const SearchVermicompostInspectionsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterVermicompostInspectionsEvent extends VermicompostInspectionsEvent {
  final String? status;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? fromDate;
  final String? toDate;

  const FilterVermicompostInspectionsEvent({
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

class CreateVermicompostInspectionEvent extends VermicompostInspectionsEvent {
  final int vermicompostUnitId;
  final String inspectionStatus;
  final String inspectionDate;
  final String? remarks;
  final File? photo;

  const CreateVermicompostInspectionEvent({
    required this.vermicompostUnitId,
    required this.inspectionStatus,
    required this.inspectionDate,
    this.remarks,
    this.photo,
  });

  @override
  List<Object?> get props => [
        vermicompostUnitId,
        inspectionStatus,
        inspectionDate,
        remarks,
        photo,
      ];
}

class UpdateVermicompostInspectionEvent extends VermicompostInspectionsEvent {
  final int id;
  final int vermicompostUnitId;
  final String inspectionStatus;
  final String inspectionDate;
  final String? remarks;
  final File? photo;

  const UpdateVermicompostInspectionEvent({
    required this.id,
    required this.vermicompostUnitId,
    required this.inspectionStatus,
    required this.inspectionDate,
    this.remarks,
    this.photo,
  });

  @override
  List<Object?> get props => [
        id,
        vermicompostUnitId,
        inspectionStatus,
        inspectionDate,
        remarks,
        photo,
      ];
}

class DeleteVermicompostInspectionEvent extends VermicompostInspectionsEvent {
  final int id;

  const DeleteVermicompostInspectionEvent(this.id);

  @override
  List<Object?> get props => [id];
}

// STATES
abstract class VermicompostInspectionsState extends Equatable {
  const VermicompostInspectionsState();

  @override
  List<Object?> get props => [];
}

class VermicompostInspectionsInitial extends VermicompostInspectionsState {}

class VermicompostInspectionsLoading extends VermicompostInspectionsState {}

class VermicompostInspectionsLoaded extends VermicompostInspectionsState {
  final List<VermicompostInspectionEntity> allInspections;
  final List<VermicompostInspectionEntity> filteredInspections;
  final VermicompostInspectionSummaryEntity summary;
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

  const VermicompostInspectionsLoaded({
    required this.allInspections,
    required this.filteredInspections,
    this.summary = const VermicompostInspectionSummaryEntity(),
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

  VermicompostInspectionsLoaded copyWith({
    List<VermicompostInspectionEntity>? allInspections,
    List<VermicompostInspectionEntity>? filteredInspections,
    VermicompostInspectionSummaryEntity? summary,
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
    return VermicompostInspectionsLoaded(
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

class VermicompostInspectionsError extends VermicompostInspectionsState {
  final String message;

  const VermicompostInspectionsError(this.message);

  @override
  List<Object?> get props => [message];
}

class VermicompostInspectionOperationSuccess
    extends VermicompostInspectionsState {
  final String message;

  const VermicompostInspectionOperationSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class VermicompostInspectionOperationFailure
    extends VermicompostInspectionsState {
  final String message;

  const VermicompostInspectionOperationFailure(this.message);

  @override
  List<Object?> get props => [message];
}

// BLOC
class VermicompostInspectionsBloc
    extends Bloc<VermicompostInspectionsEvent, VermicompostInspectionsState> {
  final GetVermicompostInspectionsUseCase getVermicompostInspections;
  final GetVermicompostInspectionFormDataUseCase
      getVermicompostInspectionFormData;
  final CreateVermicompostInspectionUseCase createVermicompostInspection;
  final UpdateVermicompostInspectionUseCase updateVermicompostInspection;
  final DeleteVermicompostInspectionUseCase deleteVermicompostInspection;

  VermicompostInspectionsBloc({
    required this.getVermicompostInspections,
    required this.getVermicompostInspectionFormData,
    required this.createVermicompostInspection,
    required this.updateVermicompostInspection,
    required this.deleteVermicompostInspection,
  }) : super(VermicompostInspectionsInitial()) {
    on<LoadVermicompostInspectionsRequested>(_onLoadInspections);
    on<SearchVermicompostInspectionsEvent>(_onSearch);
    on<FilterVermicompostInspectionsEvent>(_onFilter);
    on<CreateVermicompostInspectionEvent>(_onCreateInspection);
    on<UpdateVermicompostInspectionEvent>(_onUpdateInspection);
    on<DeleteVermicompostInspectionEvent>(_onDeleteInspection);
  }

  Future<void> _onLoadInspections(
    LoadVermicompostInspectionsRequested event,
    Emitter<VermicompostInspectionsState> emit,
  ) async {
    if (state is! VermicompostInspectionsLoaded || event.refresh) {
      emit(VermicompostInspectionsLoading());
    }

    final res = await getVermicompostInspections(
      page: event.page,
      status: event.status,
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      fromDate: event.fromDate,
      toDate: event.toDate,
    );

    if (res is Success<VermicompostInspectionListResponseEntity>) {
      final data = res.data;
      emit(
        VermicompostInspectionsLoaded(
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
    } else if (res
        is FailureResult<VermicompostInspectionListResponseEntity>) {
      emit(VermicompostInspectionsError(res.failure.message));
    }
  }

  void _onSearch(
    SearchVermicompostInspectionsEvent event,
    Emitter<VermicompostInspectionsState> emit,
  ) {
    if (state is VermicompostInspectionsLoaded) {
      final current = state as VermicompostInspectionsLoaded;
      final q = event.query.trim().toLowerCase();

      final filtered = current.allInspections.where((item) {
        if (q.isEmpty) return true;

        final unitName =
            item.vermicompostUnit?.vermicompostName.toLowerCase() ?? '';
        final unitId =
            item.vermicompostUnit?.vermicompostUnitId.toLowerCase() ?? '';
        final blockName =
            item.vermicompostUnit?.blockName?.toLowerCase() ?? '';
        final panchayatName =
            item.vermicompostUnit?.panchayatName?.toLowerCase() ?? '';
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
    FilterVermicompostInspectionsEvent event,
    Emitter<VermicompostInspectionsState> emit,
  ) async {
    add(
      LoadVermicompostInspectionsRequested(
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
    CreateVermicompostInspectionEvent event,
    Emitter<VermicompostInspectionsState> emit,
  ) async {
    final res = await createVermicompostInspection(
      vermicompostUnitId: event.vermicompostUnitId,
      inspectionStatus: event.inspectionStatus,
      inspectionDate: event.inspectionDate,
      remarks: event.remarks,
      photo: event.photo,
    );

    if (res is Success<Map<String, dynamic>>) {
      final msg = res.data['message']?.toString() ??
          'Vermicompost inspection recorded successfully';
      emit(VermicompostInspectionOperationSuccess(msg));
      add(const LoadVermicompostInspectionsRequested(refresh: true));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(VermicompostInspectionOperationFailure(res.failure.message));
    }
  }

  Future<void> _onUpdateInspection(
    UpdateVermicompostInspectionEvent event,
    Emitter<VermicompostInspectionsState> emit,
  ) async {
    final res = await updateVermicompostInspection(
      id: event.id,
      vermicompostUnitId: event.vermicompostUnitId,
      inspectionStatus: event.inspectionStatus,
      inspectionDate: event.inspectionDate,
      remarks: event.remarks,
      photo: event.photo,
    );

    if (res is Success<Map<String, dynamic>>) {
      final msg = res.data['message']?.toString() ??
          'Vermicompost inspection updated successfully';
      emit(VermicompostInspectionOperationSuccess(msg));
      add(const LoadVermicompostInspectionsRequested(refresh: true));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(VermicompostInspectionOperationFailure(res.failure.message));
    }
  }

  Future<void> _onDeleteInspection(
    DeleteVermicompostInspectionEvent event,
    Emitter<VermicompostInspectionsState> emit,
  ) async {
    final res = await deleteVermicompostInspection(event.id);

    if (res is Success<Map<String, dynamic>>) {
      final msg = res.data['message']?.toString() ??
          'Vermicompost inspection deleted successfully';
      emit(VermicompostInspectionOperationSuccess(msg));
      add(const LoadVermicompostInspectionsRequested(refresh: true));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(VermicompostInspectionOperationFailure(res.failure.message));
    }
  }
}
