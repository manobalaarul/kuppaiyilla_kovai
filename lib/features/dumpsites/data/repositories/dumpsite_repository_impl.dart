import 'dart:io';

import '../../../../core/network/result.dart';
import '../../../config/data/models/config_model.dart';
import '../../domain/entities/dumpsite_cleaning_entity.dart';
import '../../domain/entities/dumpsite_entity.dart';
import '../../domain/entities/dumpsite_inspection_entity.dart';
import '../../domain/repositories/dumpsite_repository.dart';
import '../datasources/dumpsite_datasource.dart';

class DumpsiteRepositoryImpl implements DumpsiteRepository {
  final DumpsiteDataSource dataSource;

  DumpsiteRepositoryImpl({required this.dataSource});

  @override
  Future<Result<List<DumpsiteCleaningEntity>>> getDumpsiteCleanings({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic dumpsiteId,
    String? status,
  }) {
    return dataSource.getDumpsiteCleanings(
      page: page,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      dumpsiteId: dumpsiteId,
      status: status,
    );
  }

  @override
  Future<Result<({DumpsiteCleaningEntity cleaning, List<ConfigUser> users})>>
      getDumpsiteCleaningEditData(dynamic id) {
    return dataSource.getDumpsiteCleaningEditData(id);
  }

  @override
  Future<Result<List<DumpsiteEntity>>> getDumpsites({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? habitationCode,
  }) {
    return dataSource.getDumpsites(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      habitationCode: habitationCode,
    );
  }

  @override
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
  }) {
    return dataSource.createDumpsiteCleaning(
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

  @override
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
  }) {
    return dataSource.updateDumpsiteCleaning(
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

  @override
  Future<Result<List<DumpsiteInspectionEntity>>> getDumpsiteInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic dumpsiteId,
    String? status,
  }) {
    return dataSource.getDumpsiteInspections(
      page: page,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      dumpsiteId: dumpsiteId,
      status: status,
    );
  }

  @override
  Future<Result<DumpsiteInspectionFormMetadata>> getDumpsiteInspectionCreateMeta({
    dynamic dumpsiteId,
  }) {
    return dataSource.getDumpsiteInspectionCreateMeta(dumpsiteId: dumpsiteId);
  }

  @override
  Future<Result<DumpsiteInspectionFormMetadata>> getDumpsiteInspectionEditMeta(
    dynamic id,
  ) {
    return dataSource.getDumpsiteInspectionEditMeta(id);
  }

  @override
  Future<Result<Map<String, dynamic>>> createDumpsiteInspection({
    required dynamic dumpsiteId,
    required String inspectionStatus,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    String? remarks,
    File? photo,
  }) {
    return dataSource.createDumpsiteInspection(
      dumpsiteId: dumpsiteId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      latitude: latitude,
      longitude: longitude,
      remarks: remarks,
      photo: photo,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> updateDumpsiteInspection({
    required dynamic id,
    required dynamic dumpsiteId,
    required String inspectionStatus,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    String? remarks,
    File? photo,
  }) {
    return dataSource.updateDumpsiteInspection(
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
