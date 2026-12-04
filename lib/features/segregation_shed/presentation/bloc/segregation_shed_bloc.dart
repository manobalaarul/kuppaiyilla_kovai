import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../domain/entities/segregation_shed_operation_entity.dart';
import '../../domain/usecases/segregation_shed_usecases.dart';

// Events
abstract class SegregationShedEvent extends Equatable {
  const SegregationShedEvent();

  @override
  List<Object?> get props => [];
}

class LoadSegregationShedOperationsRequested extends SegregationShedEvent {
  final bool refresh;
  final int page;
  final SegregationShedFilter? filter;

  const LoadSegregationShedOperationsRequested({
    this.refresh = false,
    this.page = 1,
    this.filter,
  });

  @override
  List<Object?> get props => [refresh, page, filter];
}

class ApplySegregationShedFilterEvent extends SegregationShedEvent {
  final SegregationShedFilter filter;

  const ApplySegregationShedFilterEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}

class ResetSegregationShedFilterEvent extends SegregationShedEvent {
  const ResetSegregationShedFilterEvent();
}

class SearchSegregationShedOperationsEvent extends SegregationShedEvent {
  final String query;

  const SearchSegregationShedOperationsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class LoadSegregationShedFormDataRequested extends SegregationShedEvent {
  const LoadSegregationShedFormDataRequested();
}

class CreateSegregationShedOperationRequested extends SegregationShedEvent {
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String operationDate;
  final double totalWeight;
  final dynamic shedUnitId;
  final dynamic compostUnitId;
  final dynamic compostOperationId;
  final double wetWasteWeight;
  final double dryWasteWeight;
  final double plasticWasteWeight;
  final double sanitaryWasteWeight;
  final double electronicWasteWeight;
  final String activeMode;
  final double plasticBottlesWeight;
  final double plasticCoversWeight;
  final double milkCoverWeight;
  final double cardBoardWeight;
  final double othersWeight;
  final dynamic mccUnitId;
  final double mccWeight;
  final dynamic vermicompostUnitId;
  final double vermicompostWeight;
  final dynamic pwmuId;
  final double pwmuWeight;
  final dynamic otherUnitId;
  final double otherWeight;
  final int? pitNumber;
  final double? pitWeightEntry;
  final dynamic workerId;
  final String status;
  final int operationalStatusId;
  final String? remarks;
  final List<File> photos;
  final List<File> pitPhotos;

  const CreateSegregationShedOperationRequested({
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.operationDate,
    required this.totalWeight,
    this.shedUnitId,
    this.compostUnitId,
    this.compostOperationId,
    this.wetWasteWeight = 0.0,
    this.dryWasteWeight = 0.0,
    this.plasticWasteWeight = 0.0,
    this.sanitaryWasteWeight = 0.0,
    this.electronicWasteWeight = 0.0,
    this.activeMode = 'categorization',
    this.plasticBottlesWeight = 0.0,
    this.plasticCoversWeight = 0.0,
    this.milkCoverWeight = 0.0,
    this.cardBoardWeight = 0.0,
    this.othersWeight = 0.0,
    this.mccUnitId,
    this.mccWeight = 0.0,
    this.vermicompostUnitId,
    this.vermicompostWeight = 0.0,
    this.pwmuId,
    this.pwmuWeight = 0.0,
    this.otherUnitId,
    this.otherWeight = 0.0,
    this.pitNumber,
    this.pitWeightEntry,
    this.workerId,
    this.status = 'open',
    this.operationalStatusId = 1,
    this.remarks,
    this.photos = const [],
    this.pitPhotos = const [],
  });

  @override
  List<Object?> get props => [
        districtCode,
        blockCode,
        panchayatCode,
        operationDate,
        totalWeight,
        shedUnitId,
        compostUnitId,
        compostOperationId,
        wetWasteWeight,
        dryWasteWeight,
        plasticWasteWeight,
        sanitaryWasteWeight,
        electronicWasteWeight,
        activeMode,
        plasticBottlesWeight,
        plasticCoversWeight,
        milkCoverWeight,
        cardBoardWeight,
        othersWeight,
        mccUnitId,
        mccWeight,
        vermicompostUnitId,
        vermicompostWeight,
        pwmuId,
        pwmuWeight,
        otherUnitId,
        otherWeight,
        pitNumber,
        pitWeightEntry,
        workerId,
        status,
        operationalStatusId,
        remarks,
        photos,
        pitPhotos,
      ];
}

class UpdateSegregationShedOperationRequested extends SegregationShedEvent {
  final int id;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final dynamic scshUnitId;
  final dynamic shedUnitId;
  final dynamic compostUnitId;
  final dynamic compostOperationId;
  final String operationDate;
  final double totalWeight;
  final double? totalWeightKg;
  final double? wetWasteSplit;
  final double? dryWasteSplit;
  final double? plasticWasteSplit;
  final double wetWasteWeight;
  final double dryWasteWeight;
  final double plasticWasteWeight;
  final double sanitaryWasteWeight;
  final double electronicWasteWeight;
  final String activeMode;
  final double plasticBottlesWeight;
  final double plasticCoversWeight;
  final double milkCoverWeight;
  final double cardBoardWeight;
  final double othersWeight;
  final List<dynamic>? teamMembers;
  final dynamic mccId;
  final dynamic mccUnitId;
  final double mccWeight;
  final dynamic vermicompostUnitId;
  final double vermicompostWeight;
  final dynamic pwmuId;
  final double pwmuWeight;
  final dynamic otherUnitId;
  final double otherWeight;
  final int? pitNumber;
  final double? pitWeightEntry;
  final dynamic workerId;
  final dynamic plasticUnitId;
  final double plasticWeight;
  final double balanceWeight;
  final String status;
  final int operationalStatusId;
  final String? remarks;
  final dynamic existingPhotos;
  final List<File> photos;
  final List<File> pitPhotos;

  const UpdateSegregationShedOperationRequested({
    required this.id,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.scshUnitId,
    this.shedUnitId,
    this.compostUnitId,
    this.compostOperationId,
    required this.operationDate,
    required this.totalWeight,
    this.totalWeightKg,
    this.wetWasteSplit,
    this.dryWasteSplit,
    this.plasticWasteSplit,
    this.wetWasteWeight = 0.0,
    this.dryWasteWeight = 0.0,
    this.plasticWasteWeight = 0.0,
    this.sanitaryWasteWeight = 0.0,
    this.electronicWasteWeight = 0.0,
    this.activeMode = 'categorization',
    this.plasticBottlesWeight = 0.0,
    this.plasticCoversWeight = 0.0,
    this.milkCoverWeight = 0.0,
    this.cardBoardWeight = 0.0,
    this.othersWeight = 0.0,
    this.teamMembers,
    this.mccId,
    this.mccUnitId,
    this.mccWeight = 0.0,
    this.vermicompostUnitId,
    this.vermicompostWeight = 0.0,
    this.pwmuId,
    this.pwmuWeight = 0.0,
    this.otherUnitId,
    this.otherWeight = 0.0,
    this.pitNumber,
    this.pitWeightEntry,
    this.workerId,
    this.plasticUnitId,
    this.plasticWeight = 0.0,
    this.balanceWeight = 0.0,
    required this.status,
    this.operationalStatusId = 1,
    this.remarks,
    this.existingPhotos,
    this.photos = const [],
    this.pitPhotos = const [],
  });

  @override
  List<Object?> get props => [
        id,
        districtCode,
        blockCode,
        panchayatCode,
        scshUnitId,
        shedUnitId,
        compostUnitId,
        compostOperationId,
        operationDate,
        totalWeight,
        totalWeightKg,
        wetWasteSplit,
        dryWasteSplit,
        plasticWasteSplit,
        wetWasteWeight,
        dryWasteWeight,
        plasticWasteWeight,
        sanitaryWasteWeight,
        electronicWasteWeight,
        activeMode,
        plasticBottlesWeight,
        plasticCoversWeight,
        milkCoverWeight,
        cardBoardWeight,
        othersWeight,
        teamMembers,
        mccId,
        mccUnitId,
        mccWeight,
        vermicompostUnitId,
        vermicompostWeight,
        pwmuId,
        pwmuWeight,
        otherUnitId,
        otherWeight,
        pitNumber,
        pitWeightEntry,
        workerId,
        plasticUnitId,
        plasticWeight,
        balanceWeight,
        status,
        operationalStatusId,
        remarks,
        existingPhotos,
        photos,
        pitPhotos,
      ];
}

class DeleteSegregationShedOperationRequested extends SegregationShedEvent {
  final int id;

  const DeleteSegregationShedOperationRequested(this.id);

  @override
  List<Object?> get props => [id];
}

// State
class SegregationShedState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final bool isLoadingFormData;
  final List<SegregationShedOperationEntity> allItems;
  final List<SegregationShedOperationEntity> filteredItems;
  final SegregationShedSummary summary;
  final SegregationShedFilter filter;
  final SegregationShedFormData? formData;
  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;
  final int currentPage;
  final int totalItems;

  const SegregationShedState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.isLoadingFormData = false,
    this.allItems = const [],
    this.filteredItems = const [],
    this.summary = const SegregationShedSummary(),
    this.filter = const SegregationShedFilter(),
    this.formData,
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
    this.currentPage = 1,
    this.totalItems = 0,
  });

  SegregationShedState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    bool? isLoadingFormData,
    List<SegregationShedOperationEntity>? allItems,
    List<SegregationShedOperationEntity>? filteredItems,
    SegregationShedSummary? summary,
    SegregationShedFilter? filter,
    SegregationShedFormData? formData,
    String? searchQuery,
    String? errorMessage,
    String? successMessage,
    int? currentPage,
    int? totalItems,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return SegregationShedState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isLoadingFormData: isLoadingFormData ?? this.isLoadingFormData,
      allItems: allItems ?? this.allItems,
      filteredItems: filteredItems ?? this.filteredItems,
      summary: summary ?? this.summary,
      filter: filter ?? this.filter,
      formData: formData ?? this.formData,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
      currentPage: currentPage ?? this.currentPage,
      totalItems: totalItems ?? this.totalItems,
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        isLoadingFormData,
        allItems,
        filteredItems,
        summary,
        filter,
        formData,
        searchQuery,
        errorMessage,
        successMessage,
        currentPage,
        totalItems,
      ];
}

// Bloc
class SegregationShedBloc
    extends Bloc<SegregationShedEvent, SegregationShedState> {
  final GetSegregationShedOperationsUseCase getSegregationShedOperationsUseCase;
  final GetSegregationShedFormDataUseCase getSegregationShedFormDataUseCase;
  final CreateSegregationShedOperationUseCase
      createSegregationShedOperationUseCase;
  final UpdateSegregationShedOperationUseCase
      updateSegregationShedOperationUseCase;
  final DeleteSegregationShedOperationUseCase
      deleteSegregationShedOperationUseCase;

  SegregationShedBloc({
    required this.getSegregationShedOperationsUseCase,
    required this.getSegregationShedFormDataUseCase,
    required this.createSegregationShedOperationUseCase,
    required this.updateSegregationShedOperationUseCase,
    required this.deleteSegregationShedOperationUseCase,
  }) : super(const SegregationShedState()) {
    on<LoadSegregationShedOperationsRequested>(_onLoadOperations);
    on<ApplySegregationShedFilterEvent>(_onApplyFilter);
    on<ResetSegregationShedFilterEvent>(_onResetFilter);
    on<SearchSegregationShedOperationsEvent>(_onSearchOperations);
    on<LoadSegregationShedFormDataRequested>(_onLoadFormData);
    on<CreateSegregationShedOperationRequested>(_onCreateOperation);
    on<UpdateSegregationShedOperationRequested>(_onUpdateOperation);
    on<DeleteSegregationShedOperationRequested>(_onDeleteOperation);
  }

  Future<void> _onLoadOperations(
    LoadSegregationShedOperationsRequested event,
    Emitter<SegregationShedState> emit,
  ) async {
    final targetFilter = event.filter ?? state.filter;

    emit(state.copyWith(
      isLoading: true,
      filter: targetFilter,
      clearError: true,
      clearSuccess: true,
    ));

    final result = await getSegregationShedOperationsUseCase(
      page: event.page,
      filter: targetFilter,
    );

    if (result is Success<SegregationShedListResult>) {
      final res = result.data;
      final items = res.items;
      final filtered = _applySearch(items, state.searchQuery);
      emit(state.copyWith(
        isLoading: false,
        allItems: items,
        filteredItems: filtered,
        summary: res.summary,
        currentPage: res.currentPage,
        totalItems: res.total,
      ));
    } else if (result is FailureResult<SegregationShedListResult>) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  Future<void> _onApplyFilter(
    ApplySegregationShedFilterEvent event,
    Emitter<SegregationShedState> emit,
  ) async {
    add(LoadSegregationShedOperationsRequested(
      refresh: true,
      page: 1,
      filter: event.filter,
    ));
  }

  Future<void> _onResetFilter(
    ResetSegregationShedFilterEvent event,
    Emitter<SegregationShedState> emit,
  ) async {
    const emptyFilter = SegregationShedFilter();
    add(const LoadSegregationShedOperationsRequested(
      refresh: true,
      page: 1,
      filter: emptyFilter,
    ));
  }

  void _onSearchOperations(
    SearchSegregationShedOperationsEvent event,
    Emitter<SegregationShedState> emit,
  ) {
    final query = event.query;
    final filtered = _applySearch(state.allItems, query);
    emit(state.copyWith(
      searchQuery: query,
      filteredItems: filtered,
    ));
  }

  Future<void> _onLoadFormData(
    LoadSegregationShedFormDataRequested event,
    Emitter<SegregationShedState> emit,
  ) async {
    emit(state.copyWith(isLoadingFormData: true));

    final result = await getSegregationShedFormDataUseCase();

    if (result is Success<SegregationShedFormData>) {
      emit(state.copyWith(
        isLoadingFormData: false,
        formData: result.data,
      ));
    } else if (result is FailureResult<SegregationShedFormData>) {
      emit(state.copyWith(
        isLoadingFormData: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  Future<void> _onCreateOperation(
    CreateSegregationShedOperationRequested event,
    Emitter<SegregationShedState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final result = await createSegregationShedOperationUseCase(
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      operationDate: event.operationDate,
      totalWeight: event.totalWeight,
      shedUnitId: event.shedUnitId,
      compostUnitId: event.compostUnitId,
      compostOperationId: event.compostOperationId,
      wetWasteWeight: event.wetWasteWeight,
      dryWasteWeight: event.dryWasteWeight,
      plasticWasteWeight: event.plasticWasteWeight,
      sanitaryWasteWeight: event.sanitaryWasteWeight,
      electronicWasteWeight: event.electronicWasteWeight,
      activeMode: event.activeMode,
      plasticBottlesWeight: event.plasticBottlesWeight,
      plasticCoversWeight: event.plasticCoversWeight,
      milkCoverWeight: event.milkCoverWeight,
      cardBoardWeight: event.cardBoardWeight,
      othersWeight: event.othersWeight,
      mccUnitId: event.mccUnitId,
      mccWeight: event.mccWeight,
      vermicompostUnitId: event.vermicompostUnitId,
      vermicompostWeight: event.vermicompostWeight,
      pwmuId: event.pwmuId,
      pwmuWeight: event.pwmuWeight,
      otherUnitId: event.otherUnitId,
      otherWeight: event.otherWeight,
      pitNumber: event.pitNumber,
      pitWeightEntry: event.pitWeightEntry,
      workerId: event.workerId,
      status: event.status,
      operationalStatusId: event.operationalStatusId,
      remarks: event.remarks,
      photos: event.photos,
      pitPhotos: event.pitPhotos,
    );

    if (result is Success<Map<String, dynamic>>) {
      final msg = result.data['message']?.toString() ??
          'Segregation Shed Operation recorded successfully';
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: msg,
      ));
      add(const LoadSegregationShedOperationsRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  Future<void> _onUpdateOperation(
    UpdateSegregationShedOperationRequested event,
    Emitter<SegregationShedState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final result = await updateSegregationShedOperationUseCase(
      id: event.id,
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      scshUnitId: event.scshUnitId,
      shedUnitId: event.shedUnitId,
      compostUnitId: event.compostUnitId,
      compostOperationId: event.compostOperationId,
      operationDate: event.operationDate,
      totalWeight: event.totalWeight,
      totalWeightKg: event.totalWeightKg,
      wetWasteSplit: event.wetWasteSplit,
      dryWasteSplit: event.dryWasteSplit,
      plasticWasteSplit: event.plasticWasteSplit,
      wetWasteWeight: event.wetWasteWeight,
      dryWasteWeight: event.dryWasteWeight,
      plasticWasteWeight: event.plasticWasteWeight,
      sanitaryWasteWeight: event.sanitaryWasteWeight,
      electronicWasteWeight: event.electronicWasteWeight,
      activeMode: event.activeMode,
      plasticBottlesWeight: event.plasticBottlesWeight,
      plasticCoversWeight: event.plasticCoversWeight,
      milkCoverWeight: event.milkCoverWeight,
      cardBoardWeight: event.cardBoardWeight,
      othersWeight: event.othersWeight,
      teamMembers: event.teamMembers,
      mccId: event.mccId,
      mccUnitId: event.mccUnitId,
      mccWeight: event.mccWeight,
      vermicompostUnitId: event.vermicompostUnitId,
      vermicompostWeight: event.vermicompostWeight,
      pwmuId: event.pwmuId,
      pwmuWeight: event.pwmuWeight,
      otherUnitId: event.otherUnitId,
      otherWeight: event.otherWeight,
      pitNumber: event.pitNumber,
      pitWeightEntry: event.pitWeightEntry,
      workerId: event.workerId,
      plasticUnitId: event.plasticUnitId,
      plasticWeight: event.plasticWeight,
      balanceWeight: event.balanceWeight,
      status: event.status,
      operationalStatusId: event.operationalStatusId,
      remarks: event.remarks,
      existingPhotos: event.existingPhotos,
      photos: event.photos,
      pitPhotos: event.pitPhotos,
    );

    if (result is Success<Map<String, dynamic>>) {
      final msg = result.data['message']?.toString() ??
          'Operation updated successfully';
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: msg,
      ));
      add(const LoadSegregationShedOperationsRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  Future<void> _onDeleteOperation(
    DeleteSegregationShedOperationRequested event,
    Emitter<SegregationShedState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final result = await deleteSegregationShedOperationUseCase(event.id);

    if (result is Success<Map<String, dynamic>>) {
      final msg = result.data['message']?.toString() ??
          'Operation deleted successfully';
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: msg,
      ));
      add(const LoadSegregationShedOperationsRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  List<SegregationShedOperationEntity> _applySearch(
    List<SegregationShedOperationEntity> items,
    String query,
  ) {
    if (query.trim().isEmpty) return items;
    final q = query.toLowerCase().trim();
    return items.where((item) {
      return item.shedName.toLowerCase().contains(q) ||
          item.shedUnitId.toLowerCase().contains(q) ||
          item.districtName.toLowerCase().contains(q) ||
          item.blockName.toLowerCase().contains(q) ||
          item.panchayatName.toLowerCase().contains(q) ||
          (item.compostUnitName?.toLowerCase().contains(q) ?? false) ||
          (item.workerName?.toLowerCase().contains(q) ?? false) ||
          item.status.toLowerCase().contains(q) ||
          (item.remarks?.toLowerCase().contains(q) ?? false);
    }).toList();
  }
}
