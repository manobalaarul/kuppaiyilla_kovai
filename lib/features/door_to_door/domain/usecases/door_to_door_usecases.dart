import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/door_to_door_entity.dart';
import '../entities/door_to_door_inspection_entity.dart';
import '../repositories/door_to_door_repository.dart';

class GetDoorToDoorCollectionsUseCase {
  final DoorToDoorRepository repository;

  GetDoorToDoorCollectionsUseCase(this.repository);

  Future<Result<List<DoorToDoorEntity>>> call({int page = 1}) {
    return repository.getDoorToDoorCollections(page: page);
  }
}

class GetHabitationsUseCase {
  final DoorToDoorRepository repository;

  GetHabitationsUseCase(this.repository);

  Future<Result<List<DoorToDoorHabitation>>> call(dynamic panchayatId) {
    return repository.getHabitations(panchayatId);
  }
}

class GetStreetsUseCase {
  final DoorToDoorRepository repository;

  GetStreetsUseCase(this.repository);

  Future<Result<List<DoorToDoorStreet>>> call(String habitationCode) {
    return repository.getStreets(habitationCode);
  }
}

class GetDoorToDoorVehiclesUseCase {
  final DoorToDoorRepository repository;

  GetDoorToDoorVehiclesUseCase(this.repository);

  Future<Result<List<DoorToDoorVehicle>>> call({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String streetCode,
  }) {
    return repository.getVehicles(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      streetCode: streetCode,
    );
  }
}

class CreateDoorToDoorCollectionUseCase {
  final DoorToDoorRepository repository;

  CreateDoorToDoorCollectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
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
    dynamic compostUnitId,
    dynamic shedUnitId,
    String? storageLocationMapping,
    List<File> photosFiles = const [],
  }) {
    return repository.createDoorToDoorCollection(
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
      compostUnitId: compostUnitId,
      shedUnitId: shedUnitId,
      storageLocationMapping: storageLocationMapping,
      photosFiles: photosFiles,
    );
  }
}

class GetCompostUnitOperationsUseCase {
  final DoorToDoorRepository repository;

  GetCompostUnitOperationsUseCase(this.repository);

  Future<Result<List<DoorToDoorCompostUnitOperation>>> call() {
    return repository.getCompostUnitOperations();
  }
}

class UpdateDoorToDoorCollectionUseCase {
  final DoorToDoorRepository repository;

  UpdateDoorToDoorCollectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic id,
    required String collectionDate,
    required dynamic weight,
    dynamic compostUnitId,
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
  }) {
    return repository.updateDoorToDoorCollection(
      id: id,
      collectionDate: collectionDate,
      weight: weight,
      compostUnitId: compostUnitId,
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
    );
  }
}

class GetDoorToDoorInspectionsUseCase {
  final DoorToDoorRepository repository;

  GetDoorToDoorInspectionsUseCase(this.repository);

  Future<Result<List<DoorToDoorInspectionEntity>>> call({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic collectionId,
  }) {
    return repository.getDoorToDoorInspections(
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
}

class GetDoorToDoorInspectionEditDataUseCase {
  final DoorToDoorRepository repository;

  GetDoorToDoorInspectionEditDataUseCase(this.repository);

  Future<Result<DoorToDoorInspectionFormData>> call(dynamic id) {
    return repository.getDoorToDoorInspectionEditData(id);
  }
}

class SubmitDoorToDoorInspectionUseCase {
  final DoorToDoorRepository repository;

  SubmitDoorToDoorInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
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
    return repository.submitDoorToDoorInspection(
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


