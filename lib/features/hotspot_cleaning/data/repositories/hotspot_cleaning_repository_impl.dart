import 'dart:io';

import '../../../../core/network/result.dart';
import '../../domain/entities/hotspot_cleaning_entity.dart';
import '../../domain/repositories/hotspot_cleaning_repository.dart';
import '../datasources/hotspot_cleaning_datasource.dart';

class HotspotCleaningRepositoryImpl implements HotspotCleaningRepository {
  final HotspotCleaningDataSource dataSource;

  HotspotCleaningRepositoryImpl({required this.dataSource});

  @override
  Future<Result<List<HotspotCleaningEntity>>> getHotspotCleanings({int page = 1}) {
    return dataSource.getHotspotCleanings(page: page);
  }

  @override
  Future<Result<Map<String, dynamic>>> createHotspotCleaning({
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
    return dataSource.createHotspotCleaning(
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

  @override
  Future<Result<Map<String, dynamic>>> updateHotspotCleaning({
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
    return dataSource.updateHotspotCleaning(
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

  @override
  Future<Result<Map<String, dynamic>>> getHotspotInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic hotspotId,
  }) {
    return dataSource.getHotspotInspections(
      page: page,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      hotspotId: hotspotId,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> getHotspotInspectionFormData() {
    return dataSource.getHotspotInspectionFormData();
  }

  @override
  Future<Result<Map<String, dynamic>>> createHotspotInspection({
    required dynamic hotspotId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  }) {
    return dataSource.createHotspotInspection(
      hotspotId: hotspotId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      photo: photo,
      remarks: remarks,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> updateHotspotInspection({
    required dynamic id,
    required dynamic hotspotId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  }) {
    return dataSource.updateHotspotInspection(
      id: id,
      hotspotId: hotspotId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      photo: photo,
      remarks: remarks,
    );
  }
}
