import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../domain/entities/csc_entity.dart';
import '../../domain/usecases/csc_usecases.dart';

// Events
abstract class CscEvent extends Equatable {
  const CscEvent();

  @override
  List<Object?> get props => [];
}

class LoadCscListRequested extends CscEvent {
  final bool refresh;
  final int page;

  const LoadCscListRequested({this.refresh = false, this.page = 1});

  @override
  List<Object?> get props => [refresh, page];
}

class SearchCscEvent extends CscEvent {
  final String query;

  const SearchCscEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class CreateCscRequested extends CscEvent {
  final dynamic masterCscId;
  final String cscCode;
  final int isActive;
  final dynamic workerId;
  final String inspectionDate;
  final String latitude;
  final String longitude;
  final File? photoBefore;
  final File? photoAfter;
  final File? photoComplete;
  final String? inspectionStatus;

  const CreateCscRequested({
    required this.masterCscId,
    required this.cscCode,
    required this.isActive,
    required this.workerId,
    required this.inspectionDate,
    required this.latitude,
    required this.longitude,
    this.photoBefore,
    this.photoAfter,
    this.photoComplete,
    this.inspectionStatus,
  });

  @override
  List<Object?> get props => [
    masterCscId,
    cscCode,
    isActive,
    workerId,
    inspectionDate,
    latitude,
    longitude,
    photoBefore,
    photoAfter,
    photoComplete,
    inspectionStatus,
  ];
}

class CreateCscInspectionRequested extends CscEvent {
  final dynamic cscId;
  final dynamic masterCscId;
  final String inspectionStatus;
  final String inspectionDate;
  final String inspectionOfficer;
  final File? inspectionPhoto;
  final String? remarks;

  const CreateCscInspectionRequested({
    required this.cscId,
    this.masterCscId,
    required this.inspectionStatus,
    required this.inspectionDate,
    required this.inspectionOfficer,
    this.inspectionPhoto,
    this.remarks,
  });

  @override
  List<Object?> get props => [
    cscId,
    masterCscId,
    inspectionStatus,
    inspectionDate,
    inspectionOfficer,
    inspectionPhoto,
    remarks,
  ];
}

class UpdateCscInspectionRequested extends CscEvent {
  final dynamic id;
  final dynamic cscId;
  final dynamic masterCscId;
  final String inspectionStatus;
  final String inspectionDate;
  final File? inspectionPhoto;
  final String? remarks;

  const UpdateCscInspectionRequested({
    required this.id,
    this.cscId,
    this.masterCscId,
    required this.inspectionStatus,
    required this.inspectionDate,
    this.inspectionPhoto,
    this.remarks,
  });

  @override
  List<Object?> get props => [
    id,
    cscId,
    masterCscId,
    inspectionStatus,
    inspectionDate,
    inspectionPhoto,
    remarks,
  ];
}

// State
class CscState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final List<CscEntity> allItems;
  final List<CscEntity> filteredItems;
  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;
  final int currentPage;

  const CscState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.allItems = const [],
    this.filteredItems = const [],
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
    this.currentPage = 1,
  });

  CscState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<CscEntity>? allItems,
    List<CscEntity>? filteredItems,
    String? searchQuery,
    String? errorMessage,
    String? successMessage,
    int? currentPage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return CscState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      allItems: allItems ?? this.allItems,
      filteredItems: filteredItems ?? this.filteredItems,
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
    searchQuery,
    errorMessage,
    successMessage,
    currentPage,
  ];
}

// Bloc
class CscBloc extends Bloc<CscEvent, CscState> {
  final GetCscListUseCase getCscListUseCase;
  final CreateCscUseCase createCscUseCase;
  final CreateCscInspectionUseCase? createCscInspectionUseCase;
  final UpdateCscInspectionUseCase? updateCscInspectionUseCase;
  final UpdateCscUseCase? updateCscUseCase;

  CscBloc({
    required this.getCscListUseCase,
    required this.createCscUseCase,
    this.createCscInspectionUseCase,
    this.updateCscInspectionUseCase,
    this.updateCscUseCase,
  }) : super(const CscState()) {
    on<LoadCscListRequested>(_onLoadCscList);
    on<SearchCscEvent>(_onSearchCsc);
    on<CreateCscRequested>(_onCreateCsc);
    on<CreateCscInspectionRequested>(_onCreateCscInspection);
    on<UpdateCscInspectionRequested>(_onUpdateCscInspection);
  }

  Future<void> _onLoadCscList(
    LoadCscListRequested event,
    Emitter<CscState> emit,
  ) async {
    if (event.refresh || state.allItems.isEmpty) {
      emit(
        state.copyWith(isLoading: true, clearError: true, clearSuccess: true),
      );
    }

    final result = await getCscListUseCase(page: event.page);

    if (result is Success<List<CscEntity>>) {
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
    } else if (result is FailureResult<List<CscEntity>>) {
      emit(
        state.copyWith(isLoading: false, errorMessage: result.failure.message),
      );
    }
  }

  void _onSearchCsc(SearchCscEvent event, Emitter<CscState> emit) {
    final query = event.query;
    final filtered = _applySearch(state.allItems, query);
    emit(state.copyWith(searchQuery: query, filteredItems: filtered));
  }

  List<CscEntity> _applySearch(List<CscEntity> items, String query) {
    if (query.trim().isEmpty) return items;
    final q = query.toLowerCase().trim();
    return items.where((item) {
      return item.cscCode.toLowerCase().contains(q) ||
          item.cscName.toLowerCase().contains(q) ||
          (item.inchargeName?.toLowerCase().contains(q) ?? false) ||
          (item.address?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  Future<void> _onCreateCsc(
    CreateCscRequested event,
    Emitter<CscState> emit,
  ) async {
    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true),
    );

    final result = await createCscUseCase(
      masterCscId: event.masterCscId,
      cscCode: event.cscCode,
      isActive: event.isActive,
      workerId: event.workerId,
      inspectionDate: event.inspectionDate,
      latitude: event.latitude,
      longitude: event.longitude,
      photoBefore: event.photoBefore,
      photoAfter: event.photoAfter,
      photoComplete: event.photoComplete,
      inspectionStatus: event.inspectionStatus,
    );

    if (result is Success<Map<String, dynamic>>) {
      final msg =
          result.data['message']?.toString() ??
          'CSC inspection recorded successfully';
      emit(state.copyWith(isSubmitting: false, successMessage: msg));
      // Refresh list
      add(const LoadCscListRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: result.failure.message,
        ),
      );
    }
  }

  Future<void> _onCreateCscInspection(
    CreateCscInspectionRequested event,
    Emitter<CscState> emit,
  ) async {
    if (createCscInspectionUseCase == null) return;
    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true),
    );

    final result = await createCscInspectionUseCase!(
      cscId: event.cscId,
      masterCscId: event.masterCscId,
      inspectionStatus: event.inspectionStatus,
      inspectionDate: event.inspectionDate,
      inspectionOfficer: event.inspectionOfficer,
      inspectionPhoto: event.inspectionPhoto,
      remarks: event.remarks,
    );

    if (result is Success<Map<String, dynamic>>) {
      final msg =
          result.data['message']?.toString() ??
          'CSC Inspection saved successfully';
      emit(state.copyWith(isSubmitting: false, successMessage: msg));
      add(const LoadCscListRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: result.failure.message,
        ),
      );
    }
  }

  Future<void> _onUpdateCscInspection(
    UpdateCscInspectionRequested event,
    Emitter<CscState> emit,
  ) async {
    if (updateCscInspectionUseCase == null) return;
    emit(
      state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true),
    );

    final result = await updateCscInspectionUseCase!(
      id: event.id,
      cscId: event.cscId,
      masterCscId: event.masterCscId,
      inspectionStatus: event.inspectionStatus,
      inspectionDate: event.inspectionDate,
      inspectionPhoto: event.inspectionPhoto,
      remarks: event.remarks,
    );

    if (result is Success<Map<String, dynamic>>) {
      final msg =
          result.data['message']?.toString() ??
          'CSC Inspection updated successfully';
      emit(state.copyWith(isSubmitting: false, successMessage: msg));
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
