import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/result.dart';
import '../../domain/entities/vermicompost_operation_entity.dart';
import '../../domain/usecases/vermicompost_operations_usecases.dart';
import 'vermicompost_operations_event.dart';
import 'vermicompost_operations_state.dart';

class VermicompostOperationsBloc
    extends Bloc<VermicompostOperationsEvent, VermicompostOperationsState> {
  final GetVermicompostOperationsUseCase getOperationsUseCase;
  final GetVermicompostCreateFormDataUseCase getCreateFormDataUseCase;
  final CreateVermicompostOperationUseCase createOperationUseCase;
  final UpdateVermicompostOperationUseCase updateOperationUseCase;
  final ConfirmVermicompostTransferUseCase confirmTransferUseCase;

  VermicompostOperationsBloc({
    required this.getOperationsUseCase,
    required this.getCreateFormDataUseCase,
    required this.createOperationUseCase,
    required this.updateOperationUseCase,
    required this.confirmTransferUseCase,
  }) : super(const VermicompostOperationsState()) {
    on<LoadVermicompostOperationsRequested>(_onLoadOperations);
    on<VermicompostTabChanged>(_onTabChanged);
    on<ConfirmTransferRequested>(_onConfirmTransfer);
    on<LoadVermicompostFormDataRequested>(_onLoadFormData);
    on<CreateVermicompostOperationRequested>(_onCreateOperation);
    on<UpdateVermicompostOperationRequested>(_onUpdateOperation);
  }

  Future<void> _onLoadOperations(
    LoadVermicompostOperationsRequested event,
    Emitter<VermicompostOperationsState> emit,
  ) async {
    emit(state.copyWith(
      isLoading: true,
      filter: event.filter ?? state.filter,
      clearError: true,
      clearSuccess: true,
    ));

    final res = await getOperationsUseCase(
      filter: event.filter ?? state.filter,
    );

    if (res is Success<Map<String, dynamic>>) {
      final items = res.data['items'] as List<VermicompostOperationEntity>? ?? [];
      final transfers =
          res.data['transfers'] as List<VermicompostIncomingTransferEntity>? ??
              [];
      final summary = res.data['summary'] as VermicompostSummaryEntity? ??
          state.summary;

      emit(state.copyWith(
        isLoading: false,
        operations: items,
        transfers: transfers,
        summary: summary,
      ));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: res.failure.message,
      ));
    }
  }

  void _onTabChanged(
    VermicompostTabChanged event,
    Emitter<VermicompostOperationsState> emit,
  ) {
    emit(state.copyWith(activeTab: event.tabIndex));
  }

  Future<void> _onConfirmTransfer(
    ConfirmTransferRequested event,
    Emitter<VermicompostOperationsState> emit,
  ) async {
    final updatedTransfers = state.transfers.map((t) {
      if (t.id == event.transferId) {
        return VermicompostIncomingTransferEntity(
          id: t.id,
          districtCode: t.districtCode,
          blockCode: t.blockCode,
          panchayatCode: t.panchayatCode,
          districtName: t.districtName,
          blockName: t.blockName,
          panchayatName: t.panchayatName,
          sourceCompostUnit: t.sourceCompostUnit,
          vermicompostUnit: t.vermicompostUnit,
          transferDate: t.transferDate,
          weightReceived: t.weightReceived,
          receiptStatus: event.isConfirmed ? 'confirmed' : 'rejected',
          canConfirm: false,
          compostOperationId: t.compostOperationId,
          vermicompostUnitId: t.vermicompostUnitId,
        );
      }
      return t;
    }).toList();

    emit(state.copyWith(
      transfers: updatedTransfers,
      successMessage: event.isConfirmed
          ? 'Transfer confirmed and credited to available stock'
          : 'Transfer rejected',
    ));

    await confirmTransferUseCase(
      transferId: event.transferId,
      isConfirmed: event.isConfirmed,
      sourceType: event.sourceType,
    );
  }

  Future<void> _onLoadFormData(
    LoadVermicompostFormDataRequested event,
    Emitter<VermicompostOperationsState> emit,
  ) async {
    emit(state.copyWith(isLoadingFormData: true, clearError: true));

    final res = await getCreateFormDataUseCase(
      vermicompostUnitId: event.vermicompostUnitId,
    );

    if (res is Success<VermicompostCreateFormData>) {
      emit(state.copyWith(
        isLoadingFormData: false,
        formData: res.data,
      ));
    } else if (res is FailureResult<VermicompostCreateFormData>) {
      emit(state.copyWith(
        isLoadingFormData: false,
        errorMessage: res.failure.message,
      ));
    }
  }

  Future<void> _onCreateOperation(
    CreateVermicompostOperationRequested event,
    Emitter<VermicompostOperationsState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final res = await createOperationUseCase(
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      vermicompostUnitId: event.vermicompostUnitId,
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

    if (res is Success<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        successMessage:
            res.data['message']?.toString() ?? 'Operation recorded successfully',
      ));
      add(const LoadVermicompostOperationsRequested(refresh: true));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: res.failure.message,
      ));
    }
  }

  Future<void> _onUpdateOperation(
    UpdateVermicompostOperationRequested event,
    Emitter<VermicompostOperationsState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final res = await updateOperationUseCase(
      id: event.id,
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      vermicompostUnitId: event.vermicompostUnitId,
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

    if (res is Success<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: res.data['message']?.toString() ??
            'Operation updated successfully',
      ));
      add(const LoadVermicompostOperationsRequested(refresh: true));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: res.failure.message,
      ));
    }
  }
}
