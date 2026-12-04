import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../domain/entities/hotspot_cleaning_entity.dart';
import '../../domain/usecases/hotspot_cleaning_usecases.dart';

// Events
abstract class HotspotCleaningEvent extends Equatable {
  const HotspotCleaningEvent();

  @override
  List<Object?> get props => [];
}

class LoadHotspotCleaningsRequested extends HotspotCleaningEvent {
  final bool refresh;
  final int page;

  const LoadHotspotCleaningsRequested({this.refresh = false, this.page = 1});

  @override
  List<Object?> get props => [refresh, page];
}

class SearchHotspotCleaningsEvent extends HotspotCleaningEvent {
  final String query;

  const SearchHotspotCleaningsEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class CreateHotspotCleaningRequested extends HotspotCleaningEvent {
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final dynamic hotspotId;
  final String hotspotCode;
  final String hotspotCleaned;
  final String cleaningDate;
  final dynamic cleanedBy;
  final String status;
  final String? totalWeightKg;
  final dynamic hotsportCollectionId;
  final String? operationTargetType;
  final dynamic compostUnitId;
  final dynamic shedUnitId;
  final dynamic dumpsiteId;
  final List<String> teamMembers;
  final String? remarks;
  final List<File> beforePhotosFiles;
  final List<File> duringPhotosFiles;
  final List<File> afterPhotosFiles;

  const CreateHotspotCleaningRequested({
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.hotspotId,
    required this.hotspotCode,
    required this.hotspotCleaned,
    required this.cleaningDate,
    required this.cleanedBy,
    required this.status,
    this.totalWeightKg,
    this.hotsportCollectionId,
    this.operationTargetType,
    this.compostUnitId,
    this.shedUnitId,
    this.dumpsiteId,
    this.teamMembers = const [],
    this.remarks,
    this.beforePhotosFiles = const [],
    this.duringPhotosFiles = const [],
    this.afterPhotosFiles = const [],
  });

  @override
  List<Object?> get props => [
    districtCode,
    blockCode,
    panchayatCode,
    hotspotId,
    hotspotCode,
    hotspotCleaned,
    cleaningDate,
    cleanedBy,
    status,
    totalWeightKg,
    hotsportCollectionId,
    operationTargetType,
    compostUnitId,
    shedUnitId,
    dumpsiteId,
    teamMembers,
    remarks,
    beforePhotosFiles,
    duringPhotosFiles,
    afterPhotosFiles,
  ];
}

class UpdateHotspotCleaningRequested extends HotspotCleaningEvent {
  final dynamic id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final dynamic hotspotId;
  final String hotspotCode;
  final String hotspotCleaned;
  final String cleaningDate;
  final dynamic cleanedBy;
  final String status;
  final String? totalWeightKg;
  final dynamic hotsportCollectionId;
  final String? operationTargetType;
  final dynamic compostUnitId;
  final dynamic shedUnitId;
  final dynamic dumpsiteId;
  final List<String> teamMembers;
  final String? remarks;
  final List<File> beforePhotosFiles;
  final List<File> duringPhotosFiles;
  final List<File> afterPhotosFiles;

  const UpdateHotspotCleaningRequested({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.hotspotId,
    required this.hotspotCode,
    required this.hotspotCleaned,
    required this.cleaningDate,
    required this.cleanedBy,
    required this.status,
    this.totalWeightKg,
    this.hotsportCollectionId,
    this.operationTargetType,
    this.compostUnitId,
    this.shedUnitId,
    this.dumpsiteId,
    this.teamMembers = const [],
    this.remarks,
    this.beforePhotosFiles = const [],
    this.duringPhotosFiles = const [],
    this.afterPhotosFiles = const [],
  });

  @override
  List<Object?> get props => [
    id,
    districtCode,
    blockCode,
    panchayatCode,
    hotspotId,
    hotspotCode,
    hotspotCleaned,
    cleaningDate,
    cleanedBy,
    status,
    totalWeightKg,
    hotsportCollectionId,
    operationTargetType,
    compostUnitId,
    shedUnitId,
    dumpsiteId,
    teamMembers,
    remarks,
    beforePhotosFiles,
    duringPhotosFiles,
    afterPhotosFiles,
  ];
}

// State
class HotspotCleaningState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final List<HotspotCleaningEntity> allItems;
  final List<HotspotCleaningEntity> filteredItems;
  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;
  final int currentPage;

  const HotspotCleaningState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.allItems = const [],
    this.filteredItems = const [],
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
    this.currentPage = 1,
  });

  HotspotCleaningState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<HotspotCleaningEntity>? allItems,
    List<HotspotCleaningEntity>? filteredItems,
    String? searchQuery,
    String? errorMessage,
    String? successMessage,
    int? currentPage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return HotspotCleaningState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      allItems: allItems ?? this.allItems,
      filteredItems: filteredItems ?? this.filteredItems,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      successMessage: clearSuccess ? null : (successMessage ?? this.successMessage),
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
class HotspotCleaningBloc extends Bloc<HotspotCleaningEvent, HotspotCleaningState> {
  final GetHotspotCleaningsUseCase getHotspotCleaningsUseCase;
  final CreateHotspotCleaningUseCase createHotspotCleaningUseCase;
  final UpdateHotspotCleaningUseCase updateHotspotCleaningUseCase;

  HotspotCleaningBloc({
    required this.getHotspotCleaningsUseCase,
    required this.createHotspotCleaningUseCase,
    required this.updateHotspotCleaningUseCase,
  }) : super(const HotspotCleaningState()) {
    on<LoadHotspotCleaningsRequested>(_onLoadList);
    on<SearchHotspotCleaningsEvent>(_onSearch);
    on<CreateHotspotCleaningRequested>(_onCreate);
    on<UpdateHotspotCleaningRequested>(_onUpdate);
  }

  Future<void> _onLoadList(
    LoadHotspotCleaningsRequested event,
    Emitter<HotspotCleaningState> emit,
  ) async {
    if (event.refresh || state.allItems.isEmpty) {
      emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));
    }

    final result = await getHotspotCleaningsUseCase(page: event.page);

    if (result is Success<List<HotspotCleaningEntity>>) {
      final items = result.data;
      final filtered = _applySearch(items, state.searchQuery);
      emit(state.copyWith(
        isLoading: false,
        allItems: items,
        filteredItems: filtered,
        currentPage: event.page,
      ));
    } else if (result is FailureResult<List<HotspotCleaningEntity>>) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  void _onSearch(
    SearchHotspotCleaningsEvent event,
    Emitter<HotspotCleaningState> emit,
  ) {
    final query = event.query;
    final filtered = _applySearch(state.allItems, query);
    emit(state.copyWith(
      searchQuery: query,
      filteredItems: filtered,
    ));
  }

  List<HotspotCleaningEntity> _applySearch(
    List<HotspotCleaningEntity> items,
    String query,
  ) {
    if (query.trim().isEmpty) return items;
    final q = query.toLowerCase().trim();
    return items.where((item) {
      return item.hotspotCode.toLowerCase().contains(q) ||
          item.districtCode.toLowerCase().contains(q) ||
          item.blockCode.toLowerCase().contains(q) ||
          item.panchayatCode.toLowerCase().contains(q) ||
          (item.remarks?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  Future<void> _onCreate(
    CreateHotspotCleaningRequested event,
    Emitter<HotspotCleaningState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final result = await createHotspotCleaningUseCase(
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      hotspotId: event.hotspotId,
      hotspotCode: event.hotspotCode,
      hotspotCleaned: event.hotspotCleaned,
      cleaningDate: event.cleaningDate,
      cleanedBy: event.cleanedBy,
      status: event.status,
      totalWeightKg: event.totalWeightKg,
      hotsportCollectionId: event.hotsportCollectionId,
      operationTargetType: event.operationTargetType,
      compostUnitId: event.compostUnitId,
      shedUnitId: event.shedUnitId,
      dumpsiteId: event.dumpsiteId,
      teamMembers: event.teamMembers,
      remarks: event.remarks,
      beforePhotosFiles: event.beforePhotosFiles,
      duringPhotosFiles: event.duringPhotosFiles,
      afterPhotosFiles: event.afterPhotosFiles,
    );

    if (result is Success<Map<String, dynamic>>) {
      final msg = result.data['message']?.toString() ??
          'Hotspot cleaning recorded successfully';
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: msg,
      ));
      add(const LoadHotspotCleaningsRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  Future<void> _onUpdate(
    UpdateHotspotCleaningRequested event,
    Emitter<HotspotCleaningState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final result = await updateHotspotCleaningUseCase(
      id: event.id,
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      hotspotId: event.hotspotId,
      hotspotCode: event.hotspotCode,
      hotspotCleaned: event.hotspotCleaned,
      cleaningDate: event.cleaningDate,
      cleanedBy: event.cleanedBy,
      status: event.status,
      totalWeightKg: event.totalWeightKg,
      hotsportCollectionId: event.hotsportCollectionId,
      operationTargetType: event.operationTargetType,
      compostUnitId: event.compostUnitId,
      shedUnitId: event.shedUnitId,
      dumpsiteId: event.dumpsiteId,
      teamMembers: event.teamMembers,
      remarks: event.remarks,
      beforePhotosFiles: event.beforePhotosFiles,
      duringPhotosFiles: event.duringPhotosFiles,
      afterPhotosFiles: event.afterPhotosFiles,
    );

    if (result is Success<Map<String, dynamic>>) {
      final msg = result.data['message']?.toString() ??
          'Hotspot cleaning updated successfully';
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: msg,
      ));
      add(const LoadHotspotCleaningsRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: result.failure.message,
      ));
    }
  }
}
