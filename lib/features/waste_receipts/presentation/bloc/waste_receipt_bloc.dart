import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/waste_receipt_entity.dart';
import '../../domain/usecases/waste_receipt_usecases.dart';

// Events
abstract class WasteReceiptEvent extends Equatable {
  const WasteReceiptEvent();
  @override
  List<Object?> get props => [];
}

class LoadWasteReceiptsRequested extends WasteReceiptEvent {
  final WasteType? type;
  const LoadWasteReceiptsRequested({this.type});
  @override
  List<Object?> get props => [type];
}

class FilterWasteTypeSelected extends WasteReceiptEvent {
  final WasteType? selectedType;
  const FilterWasteTypeSelected(this.selectedType);
  @override
  List<Object?> get props => [selectedType];
}

class AddWasteReceiptRequested extends WasteReceiptEvent {
  final WasteReceiptEntity receipt;
  const AddWasteReceiptRequested(this.receipt);
  @override
  List<Object?> get props => [receipt];
}

class DeleteWasteReceiptRequested extends WasteReceiptEvent {
  final String id;
  const DeleteWasteReceiptRequested(this.id);
  @override
  List<Object?> get props => [id];
}

// States
class WasteReceiptState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;
  final List<WasteReceiptEntity> allReceipts;
  final List<WasteReceiptEntity> filteredReceipts;
  final WasteType? filterType;

  const WasteReceiptState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
    this.allReceipts = const [],
    this.filteredReceipts = const [],
    this.filterType,
  });

  WasteReceiptState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    String? successMessage,
    List<WasteReceiptEntity>? allReceipts,
    List<WasteReceiptEntity>? filteredReceipts,
    WasteType? filterType,
    bool clearFilter = false,
    bool clearMessages = false,
  }) {
    return WasteReceiptState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearMessages ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearMessages
          ? null
          : (successMessage ?? this.successMessage),
      allReceipts: allReceipts ?? this.allReceipts,
      filteredReceipts: filteredReceipts ?? this.filteredReceipts,
      filterType: clearFilter ? null : (filterType ?? this.filterType),
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSubmitting,
    errorMessage,
    successMessage,
    allReceipts,
    filteredReceipts,
    filterType,
  ];
}

// Bloc
class WasteReceiptBloc extends Bloc<WasteReceiptEvent, WasteReceiptState> {
  final GetWasteReceiptsUseCase getWasteReceiptsUseCase;
  final AddWasteReceiptUseCase addWasteReceiptUseCase;
  final DeleteWasteReceiptUseCase deleteWasteReceiptUseCase;

  WasteReceiptBloc({
    required this.getWasteReceiptsUseCase,
    required this.addWasteReceiptUseCase,
    required this.deleteWasteReceiptUseCase,
  }) : super(const WasteReceiptState()) {
    on<LoadWasteReceiptsRequested>((event, emit) async {
      emit(state.copyWith(isLoading: true, clearMessages: true));
      final result = await getWasteReceiptsUseCase();
      result.when(
        success: (receipts) {
          emit(
            state.copyWith(
              isLoading: false,
              allReceipts: receipts,
              filteredReceipts: event.type != null
                  ? receipts.where((r) => r.wasteType == event.type).toList()
                  : receipts,
              filterType: event.type,
            ),
          );
        },
        failure: (f) =>
            emit(state.copyWith(isLoading: false, errorMessage: f.message)),
      );
    });

    on<FilterWasteTypeSelected>((event, emit) {
      final filtered = event.selectedType != null
          ? state.allReceipts
                .where((r) => r.wasteType == event.selectedType)
                .toList()
          : state.allReceipts;

      emit(
        state.copyWith(
          filterType: event.selectedType,
          filteredReceipts: filtered,
          clearFilter: event.selectedType == null,
        ),
      );
    });

    on<AddWasteReceiptRequested>((event, emit) async {
      emit(state.copyWith(isSubmitting: true, clearMessages: true));
      final result = await addWasteReceiptUseCase(event.receipt);
      result.when(
        success: (created) {
          final updated = [created, ...state.allReceipts];
          final filtered = state.filterType != null
              ? updated.where((r) => r.wasteType == state.filterType).toList()
              : updated;
          emit(
            state.copyWith(
              isSubmitting: false,
              allReceipts: updated,
              filteredReceipts: filtered,
              successMessage: 'Receipt added successfully',
            ),
          );
        },
        failure: (f) =>
            emit(state.copyWith(isSubmitting: false, errorMessage: f.message)),
      );
    });

    on<DeleteWasteReceiptRequested>((event, emit) async {
      final result = await deleteWasteReceiptUseCase(event.id);
      result.when(
        success: (_) {
          final updated = state.allReceipts
              .where((r) => r.id != event.id)
              .toList();
          final filtered = state.filterType != null
              ? updated.where((r) => r.wasteType == state.filterType).toList()
              : updated;
          emit(
            state.copyWith(
              allReceipts: updated,
              filteredReceipts: filtered,
              successMessage: 'Receipt deleted',
            ),
          );
        },
        failure: (f) => emit(state.copyWith(errorMessage: f.message)),
      );
    });
  }
}
