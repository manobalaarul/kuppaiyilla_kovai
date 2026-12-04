import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/dumpsite_cleaning_entity.dart';
import '../entities/dumpsite_entity.dart';
import '../entities/dumpsite_inspection_entity.dart';
import '../repositories/dumpsite_repository.dart';

class GetDumpsiteCleaningsUseCase {
  final DumpsiteRepository repository;

  GetDumpsiteCleaningsUseCase(this.repository);

  Future<Result<List<DumpsiteCleaningEntity>>> call({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic dumpsiteId,
    String? status,
  }) {
    return repository.getDumpsiteCleanings(
      page: page,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      dumpsiteId: dumpsiteId,
      status: status,
    );
  }
}

class GetDumpsitesUseCase {
  final DumpsiteRepository repository;

  GetDumpsitesUseCase(this.repository);

  Future<Result<List<DumpsiteEntity>>> call({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? habitationCode,
  }) {
    return repository.getDumpsites(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      habitationCode: habitationCode,
    );
  }
}

class CreateDumpsiteCleaningUseCase {
  final DumpsiteRepository repository;

  CreateDumpsiteCleaningUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic dumpsiteId,
    required double lengthM,
    required double breadthM,
    required double heightM,
    double? area,
    double? volume,
    required String isCleaned,
    required String status,
    required String latitude,
    required String longitude,
    required int dumpsiteAgeMonths,
    required String totalWeightKg,
    required dynamic cleanedBy,
    String? remarks,
    List<File> beforePhotos = const [],
    List<File> duringPhotos = const [],
    List<File> afterPhotos = const [],
  }) {
    return repository.createDumpsiteCleaning(
      dumpsiteId: dumpsiteId,
      lengthM: lengthM,
      breadthM: breadthM,
      heightM: heightM,
      area: area,
      volume: volume,
      isCleaned: isCleaned,
      status: status,
      latitude: latitude,
      longitude: longitude,
      dumpsiteAgeMonths: dumpsiteAgeMonths,
      totalWeightKg: totalWeightKg,
      cleanedBy: cleanedBy,
      remarks: remarks,
      beforePhotos: beforePhotos,
      duringPhotos: duringPhotos,
      afterPhotos: afterPhotos,
    );
  }
}

class UpdateDumpsiteCleaningUseCase {
  final DumpsiteRepository repository;

  UpdateDumpsiteCleaningUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic id,
    required dynamic dumpsiteId,
    required double lengthM,
    required double breadthM,
    required double heightM,
    double? area,
    double? volume,
    required String isCleaned,
    required String status,
    required String latitude,
    required String longitude,
    required int dumpsiteAgeMonths,
    required String totalWeightKg,
    required dynamic cleanedBy,
    String? remarks,
    List<File> beforePhotos = const [],
    List<File> duringPhotos = const [],
    List<File> afterPhotos = const [],
  }) {
    return repository.updateDumpsiteCleaning(
      id: id,
      dumpsiteId: dumpsiteId,
      lengthM: lengthM,
      breadthM: breadthM,
      heightM: heightM,
      area: area,
      volume: volume,
      isCleaned: isCleaned,
      status: status,
      latitude: latitude,
      longitude: longitude,
      dumpsiteAgeMonths: dumpsiteAgeMonths,
      totalWeightKg: totalWeightKg,
      cleanedBy: cleanedBy,
      remarks: remarks,
      beforePhotos: beforePhotos,
      duringPhotos: duringPhotos,
      afterPhotos: afterPhotos,
    );
  }
}

class GetDumpsiteInspectionsUseCase {
  final DumpsiteRepository repository;

  GetDumpsiteInspectionsUseCase(this.repository);

  Future<Result<List<DumpsiteInspectionEntity>>> call({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic dumpsiteId,
    String? status,
  }) {
    return repository.getDumpsiteInspections(
      page: page,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      dumpsiteId: dumpsiteId,
      status: status,
    );
  }
}

class CreateDumpsiteInspectionUseCase {
  final DumpsiteRepository repository;

  CreateDumpsiteInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic dumpsiteId,
    required String inspectionStatus,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    String? remarks,
    File? photo,
  }) {
    return repository.createDumpsiteInspection(
      dumpsiteId: dumpsiteId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      latitude: latitude,
      longitude: longitude,
      remarks: remarks,
      photo: photo,
    );
  }
}

class UpdateDumpsiteInspectionUseCase {
  final DumpsiteRepository repository;

  UpdateDumpsiteInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic id,
    required dynamic dumpsiteId,
    required String inspectionStatus,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    String? remarks,
    File? photo,
  }) {
    return repository.updateDumpsiteInspection(
      id: id,
      dumpsiteId: dumpsiteId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      latitude: latitude,
      longitude: longitude,
      remarks: remarks,
      photo: photo,
    );
  }
}
