import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../domain/entities/compost_operation_entity.dart';
import '../../domain/usecases/compost_operations_usecases.dart';

abstract class CompostOperationsEvent extends Equatable {
  const CompostOperationsEvent();
  @override
  List<Object?> get props => [];
}

class LoadCompostOperationsRequested extends CompostOperationsEvent {
  final bool refresh;
  const LoadCompostOperationsRequested({this.refresh = false});
  @override
  List<Object?> get props => [refresh];
}

class FilterCompostOperationsEvent extends CompostOperationsEvent {
  final String query;
  final String? statusFilter;
  const FilterCompostOperationsEvent({this.query = '', this.statusFilter});
  @override
  List<Object?> get props => [query, statusFilter];
}

class DeleteCompostOperationRequested extends CompostOperationsEvent {
  final int id;
  const DeleteCompostOperationRequested(this.id);
  @override
  List<Object?> get props => [id];
}

class CompostOperationsState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final List<CompostOperationEntity> allItems;
  final List<CompostOperationEntity> filteredItems;
  final double totalWeight;
  final int confirmedCount;
  final int newCount;
  final String searchQuery;
  final String statusFilter; // 'ALL', 'C', 'N'
  final String? errorMessage;
  final String? successMessage;

  const CompostOperationsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.allItems = const [],
    this.filteredItems = const [],
    this.totalWeight = 0.0,
    this.confirmedCount = 0,
    this.newCount = 0,
    this.searchQuery = '',
    this.statusFilter = 'ALL',
    this.errorMessage,
    this.successMessage,
  });

  CompostOperationsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<CompostOperationEntity>? allItems,
    List<CompostOperationEntity>? filteredItems,
    double? totalWeight,
    int? confirmedCount,
    int? newCount,
    String? searchQuery,
    String? statusFilter,
    String? errorMessage,
    String? successMessage,
    bool clearMessages = false,
  }) {
    return CompostOperationsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      allItems: allItems ?? this.allItems,
      filteredItems: filteredItems ?? this.filteredItems,
      totalWeight: totalWeight ?? this.totalWeight,
      confirmedCount: confirmedCount ?? this.confirmedCount,
      newCount: newCount ?? this.newCount,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: statusFilter ?? this.statusFilter,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearMessages ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSubmitting,
    allItems,
    filteredItems,
    totalWeight,
    confirmedCount,
    newCount,
    searchQuery,
    statusFilter,
    errorMessage,
    successMessage,
  ];
}

class CompostOperationsBloc
    extends Bloc<CompostOperationsEvent, CompostOperationsState> {
  final GetCompostOperationsUseCase getCompostOperationsUseCase;
  final DeleteCompostOperationUseCase? deleteCompostOperationUseCase;

  CompostOperationsBloc({
    required this.getCompostOperationsUseCase,
    this.deleteCompostOperationUseCase,
  }) : super(const CompostOperationsState()) {
    on<LoadCompostOperationsRequested>(_onLoad);
    on<FilterCompostOperationsEvent>(_onFilter);
    on<DeleteCompostOperationRequested>(_onDelete);
  }

  Future<void> _onLoad(
    LoadCompostOperationsRequested event,
    Emitter<CompostOperationsState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearMessages: true));

    final result = await getCompostOperationsUseCase(page: 1);

    if (result is Success<List<CompostOperationEntity>>) {
      final items = result.data;
      final totalWeight = items.fold<double>(
        0.0,
        (sum, item) => sum + item.totalWeightAsDouble,
      );
      final confirmed = items.where((e) => e.isConfirmed).length;
      final newItems = items.where((e) => !e.isConfirmed).length;

      final filtered = _applyFilter(items, state.searchQuery, state.statusFilter);

      emit(
        state.copyWith(
          isLoading: false,
          allItems: items,
          filteredItems: filtered,
          totalWeight: totalWeight,
          confirmedCount: confirmed,
          newCount: newItems,
        ),
      );
    } else if (result is FailureResult<List<CompostOperationEntity>>) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: result.failure.message,
        ),
      );
    }
  }

  void _onFilter(
    FilterCompostOperationsEvent event,
    Emitter<CompostOperationsState> emit,
  ) {
    final query = event.query;
    final status = event.statusFilter ?? state.statusFilter;
    final filtered = _applyFilter(state.allItems, query, status);

    emit(
      state.copyWith(
        searchQuery: query,
        statusFilter: status,
        filteredItems: filtered,
      ),
    );
  }

  Future<void> _onDelete(
    DeleteCompostOperationRequested event,
    Emitter<CompostOperationsState> emit,
  ) async {
    if (deleteCompostOperationUseCase == null) return;
    emit(state.copyWith(isSubmitting: true, clearMessages: true));

    final res = await deleteCompostOperationUseCase!(event.id);
    if (res is Success<Map<String, dynamic>>) {
      final updated = state.allItems.where((i) => i.id != event.id).toList();
      final totalWeight = updated.fold<double>(
        0.0,
        (sum, item) => sum + item.totalWeightAsDouble,
      );
      final confirmed = updated.where((e) => e.isConfirmed).length;
      final newItems = updated.where((e) => !e.isConfirmed).length;
      final filtered = _applyFilter(updated, state.searchQuery, state.statusFilter);

      emit(
        state.copyWith(
          isSubmitting: false,
          allItems: updated,
          filteredItems: filtered,
          totalWeight: totalWeight,
          confirmedCount: confirmed,
          newCount: newItems,
          successMessage: 'Record deleted successfully',
        ),
      );
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: res.failure.message,
        ),
      );
    }
  }

  List<CompostOperationEntity> _applyFilter(
    List<CompostOperationEntity> items,
    String query,
    String statusFilter,
  ) {
    var result = items;

    if (statusFilter != 'ALL') {
      final sf = statusFilter.toLowerCase();
      if (sf == 'close' || sf == 'closed') {
        result = result.where((e) => e.isOperationalStatusClosed).toList();
      } else if (sf == 'open') {
        result = result
            .where((e) =>
                !e.isOperationalStatusClosed &&
                (e.status.toLowerCase() == 'open' ||
                    e.operationalStatusCode?.toLowerCase() == 'open'))
            .toList();
      } else {
        result = result
            .where((e) => e.status.toUpperCase() == statusFilter.toUpperCase())
            .toList();
      }
    }

    if (query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      result = result.where((e) {
        return e.districtCode.toLowerCase().contains(q) ||
            e.blockCode.toLowerCase().contains(q) ||
            e.panchayatCode.toLowerCase().contains(q) ||
            e.getDistrictName('en').toLowerCase().contains(q) ||
            e.getBlockName('en').toLowerCase().contains(q) ||
            e.getPanchayatName('en').toLowerCase().contains(q) ||
            e.compostUnitName.toLowerCase().contains(q) ||
            e.operationDate.toLowerCase().contains(q) ||
            (e.doorToDoorVehicleNumber?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    return result;
  }
}

