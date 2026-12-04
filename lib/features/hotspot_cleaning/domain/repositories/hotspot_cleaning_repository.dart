import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/hotspot_cleaning_entity.dart';

abstract class HotspotCleaningRepository {
  Future<Result<List<HotspotCleaningEntity>>> getHotspotCleanings({int page = 1});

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
  });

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
  });

  Future<Result<Map<String, dynamic>>> getHotspotInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic hotspotId,
  });

  Future<Result<Map<String, dynamic>>> getHotspotInspectionFormData();

  Future<Result<Map<String, dynamic>>> createHotspotInspection({
    required dynamic hotspotId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  });

  Future<Result<Map<String, dynamic>>> updateHotspotInspection({
    required dynamic id,
    required dynamic hotspotId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  });
}
