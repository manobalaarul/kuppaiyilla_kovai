import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../domain/entities/mcc_operation_entity.dart';
import '../../domain/usecases/mcc_operations_usecases.dart';

abstract class MccOperationsEvent extends Equatable {
  const MccOperationsEvent();
  @override
  List<Object?> get props => [];
}

class LoadMccOperationsRequested extends MccOperationsEvent {
  final bool refresh;
  final MccOperationFilter? filter;

  const LoadMccOperationsRequested({
    this.refresh = false,
    this.filter,
  });

  @override
  List<Object?> get props => [refresh, filter];
}

class ApplyMccOperationsFilterEvent extends MccOperationsEvent {
  final MccOperationFilter filter;

  const ApplyMccOperationsFilterEvent(this.filter);

  @override
  List<Object?> get props => [filter];
}

class ResetMccOperationsFilterEvent extends MccOperationsEvent {
  const ResetMccOperationsFilterEvent();
}

class SwitchMccOperationsTabEvent extends MccOperationsEvent {
  final int tabIndex;

  const SwitchMccOperationsTabEvent(this.tabIndex);

  @override
  List<Object?> get props => [tabIndex];
}

class ConfirmTransferReceiptEvent extends MccOperationsEvent {
  final int operationId;
  final bool isReceived;
  final String sourceType;

  const ConfirmTransferReceiptEvent({
    required this.operationId,
    required this.isReceived,
    this.sourceType = 'compost',
  });

  @override
  List<Object?> get props => [operationId, isReceived, sourceType];
}

class FilterMccOperationsEvent extends MccOperationsEvent {
  final String query;
  const FilterMccOperationsEvent({this.query = ''});
  @override
  List<Object?> get props => [query];
}

class CreateMccOperationRequested extends MccOperationsEvent {
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final dynamic mccId;
  final dynamic shedUnitId;
  final dynamic compostUnitId;
  final String machineDate;
  final double totalWeight;
  final double shedWeight;
  final double balanceWeight;
  final int? pitNumber;
  final double? pitWeightEntry;
  final String? remarks;
  final List<File> photos;
  final List<File> pitPhotos;

  const CreateMccOperationRequested({
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.mccId,
    this.shedUnitId,
    this.compostUnitId,
    required this.machineDate,
    required this.totalWeight,
    required this.shedWeight,
    required this.balanceWeight,
    this.pitNumber,
    this.pitWeightEntry,
    this.remarks,
    this.photos = const [],
    this.pitPhotos = const [],
  });

  @override
  List<Object?> get props => [
        districtCode,
        blockCode,
        panchayatCode,
        mccId,
        shedUnitId,
        compostUnitId,
        machineDate,
        totalWeight,
        shedWeight,
        balanceWeight,
        pitNumber,
        pitWeightEntry,
        remarks,
        photos,
        pitPhotos,
      ];
}

class MccOperationsState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final List<MccOperationEntity> allItems;
  final List<MccOperationEntity> filteredItems;
  final MccOperationsSummary summary;
  final MccOperationFilter filter;
  final int activeTab; // 0 = Incoming Transfers, 1 = Processing & Pit Cycles
  final double totalWeight;
  final double totalShedWeight;
  final double totalBalanceWeight;
  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;

  const MccOperationsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.allItems = const [],
    this.filteredItems = const [],
    this.summary = const MccOperationsSummary(),
    this.filter = const MccOperationFilter(),
    this.activeTab = 0,
    this.totalWeight = 0.0,
    this.totalShedWeight = 0.0,
    this.totalBalanceWeight = 0.0,
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
  });

  MccOperationsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<MccOperationEntity>? allItems,
    List<MccOperationEntity>? filteredItems,
    MccOperationsSummary? summary,
    MccOperationFilter? filter,
    int? activeTab,
    double? totalWeight,
    double? totalShedWeight,
    double? totalBalanceWeight,
    String? searchQuery,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return MccOperationsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      allItems: allItems ?? this.allItems,
      filteredItems: filteredItems ?? this.filteredItems,
      summary: summary ?? this.summary,
      filter: filter ?? this.filter,
      activeTab: activeTab ?? this.activeTab,
      totalWeight: totalWeight ?? this.totalWeight,
      totalShedWeight: totalShedWeight ?? this.totalShedWeight,
      totalBalanceWeight: totalBalanceWeight ?? this.totalBalanceWeight,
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
        allItems,
        filteredItems,
        summary,
        filter,
        activeTab,
        totalWeight,
        totalShedWeight,
        totalBalanceWeight,
        searchQuery,
        errorMessage,
        successMessage,
      ];
}

class MccOperationsBloc
    extends Bloc<MccOperationsEvent, MccOperationsState> {
  final GetMccOperationsUseCase getMccOperationsUseCase;
  final CreateMccOperationUseCase createMccOperationUseCase;
  final ConfirmMccReceiptUseCase? confirmMccReceiptUseCase;

  MccOperationsBloc({
    required this.getMccOperationsUseCase,
    required this.createMccOperationUseCase,
    this.confirmMccReceiptUseCase,
  }) : super(const MccOperationsState()) {
    on<LoadMccOperationsRequested>(_onLoadMccOperations);
    on<ApplyMccOperationsFilterEvent>(_onApplyFilter);
    on<ResetMccOperationsFilterEvent>(_onResetFilter);
    on<SwitchMccOperationsTabEvent>(_onSwitchTab);
    on<ConfirmTransferReceiptEvent>(_onConfirmReceipt);
    on<FilterMccOperationsEvent>(_onFilterMccOperations);
    on<CreateMccOperationRequested>(_onCreateMccOperation);
  }

  Future<void> _onLoadMccOperations(
    LoadMccOperationsRequested event,
    Emitter<MccOperationsState> emit,
  ) async {
    final targetFilter = event.filter ?? state.filter;

    emit(state.copyWith(
      isLoading: true,
      filter: targetFilter,
      clearError: true,
    ));

    final result = await getMccOperationsUseCase(
      page: 1,
      filter: targetFilter,
    );

    if (result is Success<MccOperationsResultData>) {
      final res = result.data;
      final items = res.items;

      final totalW = items.fold<double>(0.0, (sum, i) => sum + i.totalWeight);
      final totalShedW =
          items.fold<double>(0.0, (sum, i) => sum + i.shedWeight);
      final totalBalW =
          items.fold<double>(0.0, (sum, i) => sum + i.balanceWeight);

      final filtered = _applyFilter(items, state.searchQuery);

      emit(state.copyWith(
        isLoading: false,
        allItems: items,
        filteredItems: filtered,
        summary: res.summary,
        totalWeight: totalW,
        totalShedWeight: totalShedW,
        totalBalanceWeight: totalBalW,
      ));
    } else if (result is FailureResult<MccOperationsResultData>) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  Future<void> _onApplyFilter(
    ApplyMccOperationsFilterEvent event,
    Emitter<MccOperationsState> emit,
  ) async {
    add(LoadMccOperationsRequested(refresh: true, filter: event.filter));
  }

  Future<void> _onResetFilter(
    ResetMccOperationsFilterEvent event,
    Emitter<MccOperationsState> emit,
  ) async {
    const emptyFilter = MccOperationFilter();
    add(const LoadMccOperationsRequested(refresh: true, filter: emptyFilter));
  }

  void _onSwitchTab(
    SwitchMccOperationsTabEvent event,
    Emitter<MccOperationsState> emit,
  ) {
    emit(state.copyWith(activeTab: event.tabIndex));
    // Determine table type based on tab: 0 -> incoming, 1 -> processed
    final newTableType = event.tabIndex == 0 ? 'incoming' : 'processed';
    final updatedFilter = state.filter.copyWith(tableType: newTableType);
    add(LoadMccOperationsRequested(refresh: true, filter: updatedFilter));
  }

  Future<void> _onConfirmReceipt(
    ConfirmTransferReceiptEvent event,
    Emitter<MccOperationsState> emit,
  ) async {
    final updatedAll = state.allItems.map((item) {
      if (item.id == event.operationId) {
        return MccOperationEntity(
          id: item.id,
          districtCode: item.districtCode,
          blockCode: item.blockCode,
          panchayatCode: item.panchayatCode,
          totalWeight: item.totalWeight,
          shedWeight: item.shedWeight,
          balanceWeight: item.balanceWeight,
          mccId: item.mccId,
          shedUnitId: item.shedUnitId,
          machineDate: item.machineDate,
          photos: item.photos,
          remarks: item.remarks,
          compostUnitId: item.compostUnitId,
          createdAt: item.createdAt,
          updatedAt: item.updatedAt,
          districtTranslations: item.districtTranslations,
          blockTranslations: item.blockTranslations,
          panchayatTranslations: item.panchayatTranslations,
          pitNumber: item.pitNumber,
          pitWeightEntry: item.pitWeightEntry,
          pitPhotos: item.pitPhotos,
          canEdit: item.canEdit,
          lockReason: item.lockReason,
          mccUnitId: item.mccUnitId,
          mccName: item.mccName,
          sourceCompostUnitName: item.sourceCompostUnitName,
          receiptStatus: event.isReceived ? 'confirmed' : 'rejected',
          transferDate: item.transferDate,
          weightReceived: item.weightReceived,
          tableType: item.tableType,
        );
      }
      return item;
    }).toList();

    final filtered = _applyFilter(updatedAll, state.searchQuery);
    emit(state.copyWith(
      allItems: updatedAll,
      filteredItems: filtered,
      successMessage: event.isReceived
          ? 'Transfer receipt confirmed and added to stock!'
          : 'Transfer receipt marked as not received.',
    ));

    if (confirmMccReceiptUseCase != null) {
      final res = await confirmMccReceiptUseCase!(
        operationId: event.operationId,
        isReceived: event.isReceived,
        sourceType: event.sourceType,
      );
      if (res is Success<Map<String, dynamic>>) {
        if (res.data['message'] != null) {
          emit(state.copyWith(
            successMessage: res.data['message'].toString(),
          ));
        }
      } else if (res is FailureResult<Map<String, dynamic>>) {
        emit(state.copyWith(errorMessage: res.failure.message));
      }
    }
  }

  void _onFilterMccOperations(
    FilterMccOperationsEvent event,
    Emitter<MccOperationsState> emit,
  ) {
    final filtered = _applyFilter(state.allItems, event.query);
    emit(state.copyWith(
      searchQuery: event.query,
      filteredItems: filtered,
    ));
  }

  List<MccOperationEntity> _applyFilter(
    List<MccOperationEntity> items,
    String query,
  ) {
    if (query.trim().isEmpty) return items;
    final q = query.toLowerCase().trim();

    return items.where((i) {
      final matchesCode = i.districtCode.toLowerCase().contains(q) ||
          i.blockCode.toLowerCase().contains(q) ||
          i.panchayatCode.toLowerCase().contains(q) ||
          (i.mccUnitId?.toLowerCase().contains(q) ?? false);
      final matchesName = i.getDistrictName('en').toLowerCase().contains(q) ||
          i.getDistrictName('ta').toLowerCase().contains(q) ||
          i.getBlockName('en').toLowerCase().contains(q) ||
          i.getBlockName('ta').toLowerCase().contains(q) ||
          i.getPanchayatName('en').toLowerCase().contains(q) ||
          i.getPanchayatName('ta').toLowerCase().contains(q) ||
          (i.mccName?.toLowerCase().contains(q) ?? false) ||
          (i.sourceCompostUnitName?.toLowerCase().contains(q) ?? false);
      final matchesRemarks = i.remarks?.toLowerCase().contains(q) ?? false;
      final matchesPit = i.pitNumber != null && 'pit ${i.pitNumber}'.contains(q);
      return matchesCode || matchesName || matchesRemarks || matchesPit;
    }).toList();
  }

  Future<void> _onCreateMccOperation(
    CreateMccOperationRequested event,
    Emitter<MccOperationsState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final result = await createMccOperationUseCase(
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      mccId: event.mccId,
      shedUnitId: event.shedUnitId,
      compostUnitId: event.compostUnitId,
      machineDate: event.machineDate,
      totalWeight: event.totalWeight,
      shedWeight: event.shedWeight,
      balanceWeight: event.balanceWeight,
      pitNumber: event.pitNumber,
      pitWeightEntry: event.pitWeightEntry,
      remarks: event.remarks,
      photos: event.photos,
      pitPhotos: event.pitPhotos,
    );

    if (result is Success<Map<String, dynamic>>) {
      final msg = result.data['message']?.toString() ??
          'MCC Unit Operation created successfully';
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: msg,
      ));
      add(const LoadMccOperationsRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: result.failure.message,
      ));
    }
  }
}

