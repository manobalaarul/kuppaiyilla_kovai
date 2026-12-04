import 'dart:io';

import '../../../../core/network/result.dart';
import '../../../config/data/models/config_model.dart';
import '../entities/dumpsite_cleaning_entity.dart';
import '../entities/dumpsite_entity.dart';
import '../entities/dumpsite_inspection_entity.dart';

abstract class DumpsiteRepository {
  Future<Result<List<DumpsiteCleaningEntity>>> getDumpsiteCleanings({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic dumpsiteId,
    String? status,
  });

  Future<Result<({DumpsiteCleaningEntity cleaning, List<ConfigUser> users})>>
      getDumpsiteCleaningEditData(dynamic id);

  Future<Result<List<DumpsiteEntity>>> getDumpsites({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? habitationCode,
  });

  Future<Result<Map<String, dynamic>>> createDumpsiteCleaning({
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
  });

  Future<Result<Map<String, dynamic>>> updateDumpsiteCleaning({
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
  });

  Future<Result<List<DumpsiteInspectionEntity>>> getDumpsiteInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic dumpsiteId,
    String? status,
  });

  Future<Result<DumpsiteInspectionFormMetadata>> getDumpsiteInspectionCreateMeta({
    dynamic dumpsiteId,
  });

  Future<Result<DumpsiteInspectionFormMetadata>> getDumpsiteInspectionEditMeta(
    dynamic id,
  );

  Future<Result<Map<String, dynamic>>> createDumpsiteInspection({
    required dynamic dumpsiteId,
    required String inspectionStatus,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> updateDumpsiteInspection({
    required dynamic id,
    required dynamic dumpsiteId,
    required String inspectionStatus,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    String? remarks,
    File? photo,
  });
}
