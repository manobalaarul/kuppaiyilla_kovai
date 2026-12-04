import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../data/models/pwmu_form_data_model.dart';
import '../../domain/entities/pwmu_operation_entity.dart';
import '../../domain/usecases/pwmu_operations_usecases.dart';

// Events
abstract class PwmuOperationsEvent extends Equatable {
  const PwmuOperationsEvent();

  @override
  List<Object?> get props => [];
}

class LoadPwmuOperationsRequested extends PwmuOperationsEvent {
  final bool refresh;
  final int page;

  const LoadPwmuOperationsRequested({this.refresh = false, this.page = 1});

  @override
  List<Object?> get props => [refresh, page];
}

class LoadPwmuFormDataRequested extends PwmuOperationsEvent {
  const LoadPwmuFormDataRequested();
}

class LoadPwmuEditDataRequested extends PwmuOperationsEvent {
  final int id;

  const LoadPwmuEditDataRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class SearchPwmuOperationsEvent extends PwmuOperationsEvent {
  final String query;

  const SearchPwmuOperationsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class CreatePwmuOperationRequested extends PwmuOperationsEvent {
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String pwmuUnitId;
  final String operationDate;
  final String materialType;
  final double totalWeight;
  final double shedWeight;
  final dynamic workerId;
  final dynamic compostUnitId;
  final String status;
  final String? remarks;
  final double? balanceWeight;
  final String? machineDate;
  final List<File> photos;

  const CreatePwmuOperationRequested({
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.pwmuUnitId,
    required this.operationDate,
    required this.materialType,
    required this.totalWeight,
    required this.shedWeight,
    this.workerId,
    this.compostUnitId,
    required this.status,
    this.remarks,
    this.balanceWeight,
    this.machineDate,
    this.photos = const [],
  });

  @override
  List<Object?> get props => [
    districtCode,
    blockCode,
    panchayatCode,
    pwmuUnitId,
    operationDate,
    materialType,
    totalWeight,
    shedWeight,
    workerId,
    compostUnitId,
    status,
    remarks,
    balanceWeight,
    machineDate,
    photos,
  ];
}

class UpdatePwmuOperationRequested extends PwmuOperationsEvent {
  final int id;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? pwmuUnitId;
  final String? operationDate;
  final String? machineDate;
  final String materialType;
  final double totalWeight;
  final double shedWeight;
  final double? balanceWeight;
  final dynamic workerId;
  final dynamic compostUnitId;
  final String status;
  final String? remarks;
  final double? plasticOpeningStock;
  final double? plasticCurrentStock;
  final double? recycledOpeningStock;
  final double? recycledCurrentStock;
  final double? otherOpeningStock;
  final double? otherCurrentStock;
  final dynamic existingPhotos;
  final List<File> photos;

  const UpdatePwmuOperationRequested({
    required this.id,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.pwmuUnitId,
    this.operationDate,
    this.machineDate,
    required this.materialType,
    required this.totalWeight,
    required this.shedWeight,
    this.balanceWeight,
    this.workerId,
    this.compostUnitId,
    required this.status,
    this.remarks,
    this.plasticOpeningStock,
    this.plasticCurrentStock,
    this.recycledOpeningStock,
    this.recycledCurrentStock,
    this.otherOpeningStock,
    this.otherCurrentStock,
    this.existingPhotos,
    this.photos = const [],
  });

  @override
  List<Object?> get props => [
    id,
    districtCode,
    blockCode,
    panchayatCode,
    pwmuUnitId,
    operationDate,
    machineDate,
    materialType,
    totalWeight,
    shedWeight,
    balanceWeight,
    workerId,
    compostUnitId,
    status,
    remarks,
    plasticOpeningStock,
    plasticCurrentStock,
    recycledOpeningStock,
    recycledCurrentStock,
    otherOpeningStock,
    otherCurrentStock,
    existingPhotos,
    photos,
  ];
}

class DeletePwmuOperationRequested extends PwmuOperationsEvent {
  final int id;

  const DeletePwmuOperationRequested(this.id);

  @override
  List<Object?> get props => [id];
}

// State
class PwmuOperationsState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final List<PwmuOperationEntity> allItems;
  final List<PwmuOperationEntity> filteredItems;
  final PwmuDropdownsModel? dropdowns;
  final PwmuEditDataModel? editData;
  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;
  final int currentPage;

  const PwmuOperationsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.allItems = const [],
    this.filteredItems = const [],
    this.dropdowns,
    this.editData,
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
    this.currentPage = 1,
  });

  PwmuOperationsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<PwmuOperationEntity>? allItems,
    List<PwmuOperationEntity>? filteredItems,
    PwmuDropdownsModel? dropdowns,
    PwmuEditDataModel? editData,
    String? searchQuery,
    String? errorMessage,
    String? successMessage,
    int? currentPage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return PwmuOperationsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      allItems: allItems ?? this.allItems,
      filteredItems: filteredItems ?? this.filteredItems,
      dropdowns: dropdowns ?? this.dropdowns,
      editData: editData ?? this.editData,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess
          ? null
          : (successMessage ?? this.successMessage),
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSubmitting,
    allItems,
    filteredItems,
    dropdowns,
    editData,
    searchQuery,
    errorMessage,
    successMessage,
    currentPage,
  ];
}

// Bloc
class PwmuOperationsBloc
    extends Bloc<PwmuOperationsEvent, PwmuOperationsState> {
  final GetPwmuOperationsUseCase getPwmuOperationsUseCase;
  final UpdatePwmuOperationUseCase updatePwmuOperationUseCase;
  final DeletePwmuOperationUseCase deletePwmuOperationUseCase;
  final CreatePwmuOperationUseCase? createPwmuOperationUseCase;
  final GetPwmuFormDataUseCase? getPwmuFormDataUseCase;
  final GetPwmuEditDataUseCase? getPwmuEditDataUseCase;

  PwmuOperationsBloc({
    required this.getPwmuOperationsUseCase,
    required this.updatePwmuOperationUseCase,
    required this.deletePwmuOperationUseCase,
    this.createPwmuOperationUseCase,
    this.getPwmuFormDataUseCase,
    this.getPwmuEditDataUseCase,
  }) : super(const PwmuOperationsState()) {
    on<LoadPwmuOperationsRequested>(_onLoadPwmuOperations);
    on<LoadPwmuFormDataRequested>(_onLoadPwmuFormData);
    on<LoadPwmuEditDataRequested>(_onLoadPwmuEditData);
    on<SearchPwmuOperationsEvent>(_onSearchPwmuOperations);
    on<CreatePwmuOperationRequested>(_onCreatePwmuOperation);
    on<UpdatePwmuOperationRequested>(_onUpdatePwmuOperation);
    on<DeletePwmuOperationRequested>(_onDeletePwmuOperation);
  }

  Future<void> _onLoadPwmuOperations(
    LoadPwmuOperationsRequested event,
    Emitter<PwmuOperationsState> emit,
  ) async {
    if (event.refresh || state.allItems.isEmpty) {
      emit(
        state.copyWith(isLoading: true, clearError: true, clearSuccess: true),
      );
    }

    final result = await getPwmuOperationsUseCase(page: event.page);

    if (result is Success<List<PwmuOperationEntity>>) {
      final items = result.data;
      final filtered = _applySearch(items, state.searchQuery);
      emit(
        state.copyWith(
          isLoading: false,
          allItems: items,
          filteredItems: filtered,
          currentPage: event.page,
        ),
      );
    } else if (result is FailureResult<List<PwmuOperationEntity>>) {
      emit(
        state.copyWith(isLoading: false, errorMessage: result.failure.message),
      );
    }
  }

  Future<void> _onLoadPwmuFormData(
    LoadPwmuFormDataRequested event,
    Emitter<PwmuOperationsState> emit,
  ) async {
    if (getPwmuFormDataUseCase == null) return;
    final result = await getPwmuFormDataUseCase!();
    if (result is Success<PwmuDropdownsModel>) {
      emit(state.copyWith(dropdowns: result.data));
    }
  }

  Future<void> _onLoadPwmuEditData(
    LoadPwmuEditDataRequested event,
    Emitter<PwmuOperationsState> emit,
  ) async {
    if (getPwmuEditDataUseCase == null) return;
    final result = await getPwmuEditDataUseCase!(event.id);
    if (result is Success<PwmuEditDataModel>) {
      emit(state.copyWith(editData: result.data));
    }
  }

  void _onSearchPwmuOperations(
    SearchPwmuOperationsEvent event,
    Emitter<PwmuOperationsState> emit,
  ) {
    final query = event.query;
    final filtered = _applySearch(state.allItems, query);
    emit(state.copyWith(searchQuery: query, filteredItems: filtered));
  }

  List<PwmuOperationEntity> _applySearch(
    List<PwmuOperationEntity> items,
    String query,
  ) {
    if (query.trim().isEmpty) return items;
    final q = query.toLowerCase().trim();
    return items.where((item) {
      final unitName = item.pwmuUnit?.pwmuName.toLowerCase() ?? '';
      final unitId = item.pwmuUnitId.toLowerCase();
      final dist = item.district?.getName('en').toLowerCase() ?? '';
      final blk = item.block?.getName('en').toLowerCase() ?? '';
      final pnc = item.panchayat?.getName('en').toLowerCase() ?? '';
      final mat = item.materialType.toLowerCase();
      final stat = item.status.toLowerCase();

      return unitName.contains(q) ||
          unitId.contains(q) ||
          dist.contains(q) ||
          blk.contains(q) ||
          pnc.contains(q) ||
          mat.contains(q) ||
          stat.contains(q);
    }).toList();
  }

  Future<void> _onCreatePwmuOperation(
    CreatePwmuOperationRequested event,
    Emitter<PwmuOperationsState> emit,
  ) async {
    if (createPwmuOperationUseCase == null) return;
    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true),
    );

    final result = await createPwmuOperationUseCase!(
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      pwmuUnitId: event.pwmuUnitId,
      operationDate: event.operationDate,
      materialType: event.materialType,
      totalWeight: event.totalWeight,
      shedWeight: event.shedWeight,
      workerId: event.workerId,
      compostUnitId: event.compostUnitId,
      status: event.status,
      remarks: event.remarks,
      balanceWeight: event.balanceWeight,
      machineDate: event.machineDate,
      photos: event.photos,
    );

    if (result is Success<Map<String, dynamic>>) {
      final msg =
          result.data['message']?.toString() ??
          'PWMU Operation created successfully';
      emit(state.copyWith(isSubmitting: false, successMessage: msg));
      add(const LoadPwmuOperationsRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: result.failure.message,
        ),
      );
    }
  }

  Future<void> _onUpdatePwmuOperation(
    UpdatePwmuOperationRequested event,
    Emitter<PwmuOperationsState> emit,
  ) async {
    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true),
    );

    final result = await updatePwmuOperationUseCase(
      id: event.id,
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      pwmuUnitId: event.pwmuUnitId,
      operationDate: event.operationDate,
      machineDate: event.machineDate,
      materialType: event.materialType,
      totalWeight: event.totalWeight,
      shedWeight: event.shedWeight,
      balanceWeight: event.balanceWeight,
      workerId: event.workerId,
      compostUnitId: event.compostUnitId,
      status: event.status,
      remarks: event.remarks,
      plasticOpeningStock: event.plasticOpeningStock,
      plasticCurrentStock: event.plasticCurrentStock,
      recycledOpeningStock: event.recycledOpeningStock,
      recycledCurrentStock: event.recycledCurrentStock,
      otherOpeningStock: event.otherOpeningStock,
      otherCurrentStock: event.otherCurrentStock,
      existingPhotos: event.existingPhotos,
      photos: event.photos,
    );

    if (result is Success<Map<String, dynamic>>) {
      final msg =
          result.data['message']?.toString() ??
          'PWMU Operation updated successfully';
      emit(state.copyWith(isSubmitting: false, successMessage: msg));
      add(const LoadPwmuOperationsRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: result.failure.message,
        ),
      );
    }
  }

  Future<void> _onDeletePwmuOperation(
    DeletePwmuOperationRequested event,
    Emitter<PwmuOperationsState> emit,
  ) async {
    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true),
    );

    final result = await deletePwmuOperationUseCase(event.id);

    if (result is Success<Map<String, dynamic>>) {
      emit(
        state.copyWith(
          isSubmitting: false,
          successMessage: 'PWMU Operation deleted successfully',
        ),
      );
      add(const LoadPwmuOperationsRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: result.failure.message,
        ),
      );
    }
  }
}
