import 'dart:io';

import '../../../../core/network/result.dart';
import '../../domain/entities/door_to_door_entity.dart';
import '../../domain/entities/door_to_door_inspection_entity.dart';
import '../../domain/repositories/door_to_door_repository.dart';
import '../datasources/door_to_door_datasource.dart';

class DoorToDoorRepositoryImpl implements DoorToDoorRepository {
  final DoorToDoorDataSource dataSource;

  DoorToDoorRepositoryImpl({required this.dataSource});

  @override
  Future<Result<List<DoorToDoorEntity>>> getDoorToDoorCollections({
    int page = 1,
  }) async {
    final result = await dataSource.getDoorToDoorCollections(page: page);
    if (result is Success<List<DoorToDoorEntity>>) {
      return result;
    } else if (result is FailureResult<List<DoorToDoorEntity>>) {
      return result;
    }
    return result;
  }

  @override
  Future<Result<List<DoorToDoorHabitation>>> getHabitations(dynamic panchayatId) async {
    final result = await dataSource.getHabitations(panchayatId);
    if (result is Success<List<DoorToDoorHabitation>>) {
      return result;
    } else if (result is FailureResult<List<DoorToDoorHabitation>>) {
      return result;
    }
    return result;
  }

  @override
  Future<Result<List<DoorToDoorStreet>>> getStreets(String habitationCode) async {
    final result = await dataSource.getStreets(habitationCode);
    if (result is Success<List<DoorToDoorStreet>>) {
      return result;
    } else if (result is FailureResult<List<DoorToDoorStreet>>) {
      return result;
    }
    return result;
  }

  @override
  Future<Result<List<DoorToDoorVehicle>>> getVehicles({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String streetCode,
  }) async {
    final result = await dataSource.getVehicles(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      streetCode: streetCode,
    );
    if (result is Success<List<DoorToDoorVehicle>>) {
      return result;
    } else if (result is FailureResult<List<DoorToDoorVehicle>>) {
      return result;
    }
    return result;
  }

  @override
  Future<Result<List<DoorToDoorCompostUnitOperation>>> getCompostUnitOperations() async {
    final result = await dataSource.getCompostUnitOperations();
    if (result is Success<List<DoorToDoorCompostUnitOperation>>) {
      return result;
    } else if (result is FailureResult<List<DoorToDoorCompostUnitOperation>>) {
      return result;
    }
    return result;
  }

  @override
  Future<Result<List<DoorToDoorSegregationShedOperation>>>
  getSegregationShedUnitOperations({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  }) async {
    return dataSource.getSegregationShedUnitOperations(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
    );
  }

  @override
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
  }) {
    return dataSource.createDoorToDoorCollection(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      habitationCode: habitationCode,
      streetCode: streetCode,
      vehicleNumber: vehicleNumber,
      driver: driver,
      teamMembers: teamMembers,
      collectionDate: collectionDate,
      weight: weight,
      operationalStatus: operationalStatus,
      operationTargetType: operationTargetType,
      compostUnitId: compostUnitId,
      shedUnitId: shedUnitId,
      dumpsiteId: dumpsiteId,
      storageLocationMapping: storageLocationMapping,
      commercialCount: commercialCount,
      residentialHouseCount: residentialHouseCount,
      photosFiles: photosFiles,
    );
  }

  @override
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
  }) {
    return dataSource.updateDoorToDoorCollection(
      id: id,
      collectionDate: collectionDate,
      weight: weight,
      operationTargetType: operationTargetType,
      compostUnitId: compostUnitId,
      shedUnitId: shedUnitId,
      dumpsiteId: dumpsiteId,
      status: status,
      photosFiles: photosFiles,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      habitationCode: habitationCode,
      streetCode: streetCode,
      vehicleNumber: vehicleNumber,
      driver: driver,
      teamMembers: teamMembers,
      commercialCount: commercialCount,
      residentialHouseCount: residentialHouseCount,
    );
  }

  @override
  Future<Result<List<DoorToDoorInspectionEntity>>> getDoorToDoorInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic collectionId,
  }) {
    return dataSource.getDoorToDoorInspections(
      page: page,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      inspectionStatus: inspectionStatus,
      fromDate: fromDate,
      toDate: toDate,
      collectionId: collectionId,
    );
  }

  @override
  Future<Result<DoorToDoorInspectionFormData>> getDoorToDoorInspectionEditData(
    dynamic id,
  ) {
    return dataSource.getDoorToDoorInspectionEditData(id);
  }

  @override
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
  }) {
    return dataSource.submitDoorToDoorInspection(
      collectionId: collectionId,
      inspectionId: inspectionId,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      habitationCode: habitationCode,
      streetCode: streetCode,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      photo: photo,
      remarks: remarks,
      returnTo: returnTo,
    );
  }
}

