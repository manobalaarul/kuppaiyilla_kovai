import 'package:equatable/equatable.dart';
import '../../domain/entities/vermicompost_operation_entity.dart';

class VermicompostOperationsState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final bool isLoadingFormData;
  final List<VermicompostOperationEntity> operations;
  final List<VermicompostIncomingTransferEntity> transfers;
  final VermicompostSummaryEntity summary;
  final int activeTab; // 0: Incoming Transfers, 1: Processing & Pit Cycles
  final VermicompostOperationFilter? filter;
  final VermicompostCreateFormData? formData;
  final String? errorMessage;
  final String? successMessage;

  const VermicompostOperationsState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.isLoadingFormData = false,
    this.operations = const [],
    this.transfers = const [],
    this.summary = const VermicompostSummaryEntity(
      totalIncomingStock: 140.0,
      totalSheddedWeight: 190.0,
      availableStockBalance: 0.0,
    ),
    this.activeTab = 0,
    this.filter,
    this.formData,
    this.errorMessage,
    this.successMessage,
  });

  VermicompostOperationsState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    bool? isLoadingFormData,
    List<VermicompostOperationEntity>? operations,
    List<VermicompostIncomingTransferEntity>? transfers,
    VermicompostSummaryEntity? summary,
    int? activeTab,
    VermicompostOperationFilter? filter,
    VermicompostCreateFormData? formData,
    String? errorMessage,
    String? successMessage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return VermicompostOperationsState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isLoadingFormData: isLoadingFormData ?? this.isLoadingFormData,
      operations: operations ?? this.operations,
      transfers: transfers ?? this.transfers,
      summary: summary ?? this.summary,
      activeTab: activeTab ?? this.activeTab,
      filter: filter ?? this.filter,
      formData: formData ?? this.formData,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage:
          clearSuccess ? null : (successMessage ?? this.successMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        isSubmitting,
        isLoadingFormData,
        operations,
        transfers,
        summary,
        activeTab,
        filter,
        formData,
        errorMessage,
        successMessage,
      ];
}
