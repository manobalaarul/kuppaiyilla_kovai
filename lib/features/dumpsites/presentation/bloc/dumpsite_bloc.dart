import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../domain/entities/dumpsite_cleaning_entity.dart';
import '../../domain/entities/dumpsite_entity.dart';
import '../../domain/entities/dumpsite_inspection_entity.dart';
import '../../domain/usecases/dumpsite_usecases.dart';
import 'dumpsite_event.dart';
import 'dumpsite_state.dart';

class DumpsiteBloc extends Bloc<DumpsiteEvent, DumpsiteState> {
  final GetDumpsiteCleaningsUseCase getDumpsiteCleaningsUseCase;
  final GetDumpsitesUseCase getDumpsitesUseCase;
  final CreateDumpsiteCleaningUseCase createDumpsiteCleaningUseCase;
  final UpdateDumpsiteCleaningUseCase updateDumpsiteCleaningUseCase;
  final GetDumpsiteInspectionsUseCase getDumpsiteInspectionsUseCase;
  final CreateDumpsiteInspectionUseCase createDumpsiteInspectionUseCase;
  final UpdateDumpsiteInspectionUseCase updateDumpsiteInspectionUseCase;

  DumpsiteBloc({
    required this.getDumpsiteCleaningsUseCase,
    required this.getDumpsitesUseCase,
    required this.createDumpsiteCleaningUseCase,
    required this.updateDumpsiteCleaningUseCase,
    required this.getDumpsiteInspectionsUseCase,
    required this.createDumpsiteInspectionUseCase,
    required this.updateDumpsiteInspectionUseCase,
  }) : super(const DumpsiteState()) {
    on<LoadDumpsiteCleaningsRequested>(_onLoadCleanings);
    on<LoadDumpsitesRequested>(_onLoadDumpsites);
    on<CreateDumpsiteCleaningRequested>(_onCreateCleaning);
    on<UpdateDumpsiteCleaningRequested>(_onUpdateCleaning);
    on<LoadDumpsiteInspectionsRequested>(_onLoadInspections);
    on<CreateDumpsiteInspectionRequested>(_onCreateInspection);
    on<UpdateDumpsiteInspectionRequested>(_onUpdateInspection);
  }

  Future<void> _onLoadCleanings(
    LoadDumpsiteCleaningsRequested event,
    Emitter<DumpsiteState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true, clearSuccess: true));

    final res = await getDumpsiteCleaningsUseCase(
      page: 1,
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      dumpsiteId: event.dumpsiteId,
      status: event.status,
    );

    if (res is Success<List<DumpsiteCleaningEntity>>) {
      emit(state.copyWith(
        isLoading: false,
        cleanings: res.data,
      ));
    } else if (res is FailureResult<List<DumpsiteCleaningEntity>>) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: res.failure.message,
      ));
    }
  }

  Future<void> _onLoadDumpsites(
    LoadDumpsitesRequested event,
    Emitter<DumpsiteState> emit,
  ) async {
    final res = await getDumpsitesUseCase(
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      habitationCode: event.habitationCode,
    );

    if (res is Success<List<DumpsiteEntity>>) {
      emit(state.copyWith(dumpsites: res.data));
    }
  }

  Future<void> _onCreateCleaning(
    CreateDumpsiteCleaningRequested event,
    Emitter<DumpsiteState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));

    final res = await createDumpsiteCleaningUseCase(
      dumpsiteId: event.dumpsiteId,
      lengthM: event.lengthM,
      breadthM: event.breadthM,
      heightM: event.heightM,
      area: event.area,
      volume: event.volume,
      isCleaned: event.isCleaned,
      status: event.status,
      latitude: event.latitude,
      longitude: event.longitude,
      dumpsiteAgeMonths: event.dumpsiteAgeMonths,
      totalWeightKg: event.totalWeightKg,
      cleanedBy: event.cleanedBy,
      remarks: event.remarks,
      beforePhotos: event.beforePhotos,
      duringPhotos: event.duringPhotos,
      afterPhotos: event.afterPhotos,
    );

    if (res is Success<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: res.data['message']?.toString() ??
            'Dumpsite cleaning recorded successfully!',
      ));
      add(const LoadDumpsiteCleaningsRequested(refresh: true));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: res.failure.message,
      ));
    }
  }

  Future<void> _onUpdateCleaning(
    UpdateDumpsiteCleaningRequested event,
    Emitter<DumpsiteState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));

    final res = await updateDumpsiteCleaningUseCase(
      id: event.id,
      dumpsiteId: event.dumpsiteId,
      lengthM: event.lengthM,
      breadthM: event.breadthM,
      heightM: event.heightM,
      area: event.area,
      volume: event.volume,
      isCleaned: event.isCleaned,
      status: event.status,
      latitude: event.latitude,
      longitude: event.longitude,
      dumpsiteAgeMonths: event.dumpsiteAgeMonths,
      totalWeightKg: event.totalWeightKg,
      cleanedBy: event.cleanedBy,
      remarks: event.remarks,
      beforePhotos: event.beforePhotos,
      duringPhotos: event.duringPhotos,
      afterPhotos: event.afterPhotos,
    );

    if (res is Success<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: res.data['message']?.toString() ??
            'Dumpsite cleaning updated successfully!',
      ));
      add(const LoadDumpsiteCleaningsRequested(refresh: true));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: res.failure.message,
      ));
    }
  }

  Future<void> _onLoadInspections(
    LoadDumpsiteInspectionsRequested event,
    Emitter<DumpsiteState> emit,
  ) async {
    emit(state.copyWith(
      isLoadingInspections: true,
      clearError: true,
      clearSuccess: true,
    ));

    final res = await getDumpsiteInspectionsUseCase(
      page: 1,
      districtCode: event.districtCode,
      blockCode: event.blockCode,
      panchayatCode: event.panchayatCode,
      dumpsiteId: event.dumpsiteId,
      status: event.status,
    );

    if (res is Success<List<DumpsiteInspectionEntity>>) {
      emit(state.copyWith(
        isLoadingInspections: false,
        inspections: res.data,
      ));
    } else if (res is FailureResult<List<DumpsiteInspectionEntity>>) {
      emit(state.copyWith(
        isLoadingInspections: false,
        errorMessage: res.failure.message,
      ));
    }
  }

  Future<void> _onCreateInspection(
    CreateDumpsiteInspectionRequested event,
    Emitter<DumpsiteState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));

    final res = await createDumpsiteInspectionUseCase(
      dumpsiteId: event.dumpsiteId,
      inspectionStatus: event.inspectionStatus,
      inspectionDate: event.inspectionDate,
      latitude: event.latitude,
      longitude: event.longitude,
      remarks: event.remarks,
      photo: event.photo,
    );

    if (res is Success<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: res.data['message']?.toString() ??
            'Dumpsite inspection recorded successfully!',
      ));
      add(const LoadDumpsiteInspectionsRequested(refresh: true));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: res.failure.message,
      ));
    }
  }

  Future<void> _onUpdateInspection(
    UpdateDumpsiteInspectionRequested event,
    Emitter<DumpsiteState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearError: true, clearSuccess: true));

    final res = await updateDumpsiteInspectionUseCase(
      id: event.id,
      dumpsiteId: event.dumpsiteId,
      inspectionStatus: event.inspectionStatus,
      inspectionDate: event.inspectionDate,
      latitude: event.latitude,
      longitude: event.longitude,
      remarks: event.remarks,
      photo: event.photo,
    );

    if (res is Success<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        successMessage: res.data['message']?.toString() ??
            'Dumpsite inspection updated successfully!',
      ));
      add(const LoadDumpsiteInspectionsRequested(refresh: true));
    } else if (res is FailureResult<Map<String, dynamic>>) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: res.failure.message,
      ));
    }
  }
}
