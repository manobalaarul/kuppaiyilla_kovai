import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/result.dart';
import '../../domain/entities/door_to_door_entity.dart';
import '../../domain/usecases/door_to_door_usecases.dart';

// Events
abstract class DoorToDoorEvent extends Equatable {
  const DoorToDoorEvent();

  @override
  List<Object?> get props => [];
}

class LoadDoorToDoorListRequested extends DoorToDoorEvent {
  final bool refresh;
  final int page;

  const LoadDoorToDoorListRequested({this.refresh = false, this.page = 1});

  @override
  List<Object?> get props => [refresh, page];
}

class SearchDoorToDoorEvent extends DoorToDoorEvent {
  final String query;

  const SearchDoorToDoorEvent(this.query);

  @override
  List<Object?> get props => [query];
}

class ClearDoorToDoorMessagesEvent extends DoorToDoorEvent {
  const ClearDoorToDoorMessagesEvent();
}

class CreateDoorToDoorRequested extends DoorToDoorEvent {
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String habitationCode;
  final String streetCode;
  final String vehicleNumber;
  final dynamic driver;
  final List<String> teamMembers;
  final String collectionDate;
  final dynamic weight;
  final dynamic compostUnitId;
  final dynamic shedUnitId;
  final String? storageLocationMapping;
  final List<File> photosFiles;

  const CreateDoorToDoorRequested({
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.habitationCode,
    required this.streetCode,
    required this.vehicleNumber,
    required this.driver,
    required this.teamMembers,
    required this.collectionDate,
    required this.weight,
    this.compostUnitId,
    this.shedUnitId,
    this.storageLocationMapping,
    this.photosFiles = const [],
  });

  @override
  List<Object?> get props => [
    districtCode,
    blockCode,
    panchayatCode,
    habitationCode,
    streetCode,
    vehicleNumber,
    driver,
    teamMembers,
    collectionDate,
    weight,
    compostUnitId,
    shedUnitId,
    storageLocationMapping,
    photosFiles,
  ];
}

// State
class DoorToDoorState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final List<DoorToDoorEntity> allItems;
  final List<DoorToDoorEntity> filteredItems;
  final String searchQuery;
  final String? errorMessage;
  final String? successMessage;
  final int currentPage;

  const DoorToDoorState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.allItems = const [],
    this.filteredItems = const [],
    this.searchQuery = '',
    this.errorMessage,
    this.successMessage,
    this.currentPage = 1,
  });

  double get totalWeight {
    double total = 0.0;
    for (final item in allItems) {
      total += item.weightAsDouble;
    }
    return total;
  }

  DoorToDoorState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<DoorToDoorEntity>? allItems,
    List<DoorToDoorEntity>? filteredItems,
    String? searchQuery,
    String? errorMessage,
    String? successMessage,
    int? currentPage,
    bool clearError = false,
    bool clearSuccess = false,
  }) {
    return DoorToDoorState(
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
class DoorToDoorBloc extends Bloc<DoorToDoorEvent, DoorToDoorState> {
  final GetDoorToDoorCollectionsUseCase getDoorToDoorCollectionsUseCase;
  final CreateDoorToDoorCollectionUseCase createDoorToDoorCollectionUseCase;

  DoorToDoorBloc({
    required this.getDoorToDoorCollectionsUseCase,
    required this.createDoorToDoorCollectionUseCase,
  }) : super(const DoorToDoorState()) {
    on<LoadDoorToDoorListRequested>(_onLoadList);
    on<SearchDoorToDoorEvent>(_onSearch);
    on<ClearDoorToDoorMessagesEvent>(_onClearMessages);
    on<CreateDoorToDoorRequested>(_onCreate);
  }

  Future<void> _onLoadList(
    LoadDoorToDoorListRequested event,
    Emitter<DoorToDoorState> emit,
  ) async {
    if (event.refresh || state.allItems.isEmpty) {
      emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));
    }

    final result = await getDoorToDoorCollectionsUseCase(page: event.page);

    if (result is Success<List<DoorToDoorEntity>>) {
      final items = result.data;
      final filtered = _applySearch(items, state.searchQuery);
      emit(state.copyWith(
        isLoading: false,
        allItems: items,
        filteredItems: filtered,
        currentPage: event.page,
      ));
    } else if (result is FailureResult<List<DoorToDoorEntity>>) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: result.failure.message,
      ));
    }
  }

  void _onSearch(SearchDoorToDoorEvent event, Emitter<DoorToDoorState> emit) {
    final query = event.query;
    final filtered = _applySearch(state.allItems, query);
    emit(state.copyWith(
      searchQuery: query,
      filteredItems: filtered,
    ));
  }

  void _onClearMessages(
    ClearDoorToDoorMessagesEvent event,
    Emitter<DoorToDoorState> emit,
  ) {
    emit(state.copyWith(clearError: true, clearSuccess: true));
  }

  List<DoorToDoorEntity> _applySearch(
    List<DoorToDoorEntity> items,
    String query,
  ) {
    if (query.trim().isEmpty) return items;
    final q = query.toLowerCase().trim();
    return items.where((item) {
      return item.vehicleNumber.toLowerCase().contains(q) ||
          item.districtCode.toLowerCase().contains(q) ||
          item.blockCode.toLowerCase().contains(q) ||
          item.panchayatCode.toLowerCase().contains(q) ||
          item.collectionDate.toLowerCase().contains(q) ||
          item.getDistrictName('en').toLowerCase().contains(q) ||
          item.getDistrictName('ta').toLowerCase().contains(q) ||
          item.getBlockName('en').toLowerCase().contains(q) ||
          item.getBlockName('ta').toLowerCase().contains(q) ||
          item.getPanchayatName('en').toLowerCase().contains(q) ||
          item.getPanchayatName('ta').toLowerCase().contains(q) ||
          (item.getHabitationName('en')?.toLowerCase().contains(q) ?? false) ||
          (item.getStreetName('en')?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  Future<void> _onCreate(
    CreateDoorToDoorRequested event,
    Emitter<DoorToDoorState> emit,
  ) async {
    emit(state.copyWith(
      isSubmitting: true,
      clearError: true,
      clearSuccess: true,
    ));

    final result = await createDoorToDoorCollectionUseCase(
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      habitationCode: event.habitationCode,
      streetCode: event.streetCode,
      vehicleNumber: event.vehicleNumber,
      driver: event.driver,
      teamMembers: event.teamMembers,
      collectionDate: event.collectionDate,
      weight: event.weight,
      compostUnitId: event.compostUnitId,
      shedUnitId: event.shedUnitId,
      storageLocationMapping: event.storageLocationMapping,
      photosFiles: event.photosFiles,
    );

    if (result is Success<Map<String, dynamic>>) {
      final msg = result.data['message']?.toString() ??
          'Door to Door collection recorded successfully';
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: msg,
      ));
      // Refresh the list from the server
      add(const LoadDoorToDoorListRequested(refresh: true));
    } else if (result is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: result.failure.message,
      ));
    }
  }
}

