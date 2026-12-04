import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/door_to_door_entity.dart';
import '../entities/door_to_door_inspection_entity.dart';

abstract class DoorToDoorRepository {
  Future<Result<List<DoorToDoorEntity>>> getDoorToDoorCollections({int page = 1});

  Future<Result<List<DoorToDoorHabitation>>> getHabitations(dynamic panchayatId);

  Future<Result<List<DoorToDoorStreet>>> getStreets(String habitationCode);

  Future<Result<List<DoorToDoorVehicle>>> getVehicles({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String streetCode,
  });

  Future<Result<List<DoorToDoorCompostUnitOperation>>> getCompostUnitOperations();

  Future<Result<List<DoorToDoorSegregationShedOperation>>>
  getSegregationShedUnitOperations({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  });

  Future<Result<Map<String, dynamic>>> createDoorToDoorCollection({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String habitationCode,
    required String streetCode,
    required String vehicleNumber,
    required dynamic driver,
    required List<String> teamMembers,
    required String collectionDate,
    required dynamic weight,
    String? operationalStatus,
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
    String? storageLocationMapping,
    int? commercialCount,
    int? residentialHouseCount,
    List<File> photosFiles = const [],
  });

  Future<Result<Map<String, dynamic>>> updateDoorToDoorCollection({
    required dynamic id,
    required String collectionDate,
    required dynamic weight,
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
    required String status,
    List<File> photosFiles = const [],
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? habitationCode,
    String? streetCode,
    String? vehicleNumber,
    dynamic driver,
    List<String>? teamMembers,
    int? commercialCount,
    int? residentialHouseCount,
  });

  Future<Result<List<DoorToDoorInspectionEntity>>> getDoorToDoorInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic collectionId,
  });

  Future<Result<DoorToDoorInspectionFormData>> getDoorToDoorInspectionEditData(
    dynamic id,
  );

  Future<Result<Map<String, dynamic>>> submitDoorToDoorInspection({
    dynamic collectionId,
    dynamic inspectionId,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? habitationCode,
    String? streetCode,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
    String returnTo = 'inspection_list',
  });
}

