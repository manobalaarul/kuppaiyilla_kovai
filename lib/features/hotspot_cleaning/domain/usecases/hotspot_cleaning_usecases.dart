import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/hotspot_cleaning_entity.dart';
import '../repositories/hotspot_cleaning_repository.dart';

class GetHotspotCleaningsUseCase {
  final HotspotCleaningRepository repository;

  GetHotspotCleaningsUseCase(this.repository);

  Future<Result<List<HotspotCleaningEntity>>> call({int page = 1}) {
    return repository.getHotspotCleanings(page: page);
  }
}

class CreateHotspotCleaningUseCase {
  final HotspotCleaningRepository repository;

  CreateHotspotCleaningUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic hotspotId,
    required String hotspotCode,
    required String hotspotCleaned,
    required String cleaningDate,
    required dynamic cleanedBy,
    required String status,
    String? totalWeightKg,
    dynamic hotsportCollectionId,
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
    List<String> teamMembers = const [],
    String? remarks,
    List<File> beforePhotosFiles = const [],
    List<File> duringPhotosFiles = const [],
    List<File> afterPhotosFiles = const [],
  }) {
    return repository.createHotspotCleaning(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      hotspotId: hotspotId,
      hotspotCode: hotspotCode,
      hotspotCleaned: hotspotCleaned,
      cleaningDate: cleaningDate,
      cleanedBy: cleanedBy,
      status: status,
      totalWeightKg: totalWeightKg,
      hotsportCollectionId: hotsportCollectionId,
      operationTargetType: operationTargetType,
      compostUnitId: compostUnitId,
      shedUnitId: shedUnitId,
      dumpsiteId: dumpsiteId,
      teamMembers: teamMembers,
      remarks: remarks,
      beforePhotosFiles: beforePhotosFiles,
      duringPhotosFiles: duringPhotosFiles,
      afterPhotosFiles: afterPhotosFiles,
    );
  }
}


class UpdateHotspotCleaningUseCase {
  final HotspotCleaningRepository repository;

  UpdateHotspotCleaningUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic id,
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic hotspotId,
    required String hotspotCode,
    required String hotspotCleaned,
    required String cleaningDate,
    required dynamic cleanedBy,
    required String status,
    String? totalWeightKg,
    dynamic hotsportCollectionId,
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
    List<String> teamMembers = const [],
    String? remarks,
    List<File> beforePhotosFiles = const [],
    List<File> duringPhotosFiles = const [],
    List<File> afterPhotosFiles = const [],
  }) {
    return repository.updateHotspotCleaning(
      id: id,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      hotspotId: hotspotId,
      hotspotCode: hotspotCode,
      hotspotCleaned: hotspotCleaned,
      cleaningDate: cleaningDate,
      cleanedBy: cleanedBy,
      status: status,
      totalWeightKg: totalWeightKg,
      hotsportCollectionId: hotsportCollectionId,
      operationTargetType: operationTargetType,
      compostUnitId: compostUnitId,
      shedUnitId: shedUnitId,
      dumpsiteId: dumpsiteId,
      teamMembers: teamMembers,
      remarks: remarks,
      beforePhotosFiles: beforePhotosFiles,
      duringPhotosFiles: duringPhotosFiles,
      afterPhotosFiles: afterPhotosFiles,
    );
  }
}

class GetHotspotInspectionsUseCase {
  final HotspotCleaningRepository repository;

  GetHotspotInspectionsUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic hotspotId,
  }) {
    return repository.getHotspotInspections(
      page: page,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      hotspotId: hotspotId,
    );
  }
}

class GetHotspotInspectionFormDataUseCase {
  final HotspotCleaningRepository repository;

  GetHotspotInspectionFormDataUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call() {
    return repository.getHotspotInspectionFormData();
  }
}

class CreateHotspotInspectionUseCase {
  final HotspotCleaningRepository repository;

  CreateHotspotInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic hotspotId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  }) {
    return repository.createHotspotInspection(
      hotspotId: hotspotId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      photo: photo,
      remarks: remarks,
    );
  }
}

class UpdateHotspotInspectionUseCase {
  final HotspotCleaningRepository repository;

  UpdateHotspotInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic id,
    required dynamic hotspotId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  }) {
    return repository.updateHotspotInspection(
      id: id,
      hotspotId: hotspotId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      photo: photo,
      remarks: remarks,
    );
  }
}

