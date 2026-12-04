import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/csc_entity.dart';
import '../repositories/csc_repository.dart';

class GetCscListUseCase {
  final CscRepository repository;

  GetCscListUseCase(this.repository);

  Future<Result<List<CscEntity>>> call({int page = 1}) {
    return repository.getCscList(page: page);
  }
}

class CreateCscUseCase {
  final CscRepository repository;

  CreateCscUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic masterCscId,
    required String cscCode,
    required int isActive,
    required dynamic workerId,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    File? photoBefore,
    File? photoAfter,
    File? photoComplete,
    String? inspectionStatus,
  }) {
    return repository.createCsc(
      masterCscId: masterCscId,
      cscCode: cscCode,
      isActive: isActive,
      workerId: workerId,
      inspectionDate: inspectionDate,
      latitude: latitude,
      longitude: longitude,
      photoBefore: photoBefore,
      photoAfter: photoAfter,
      photoComplete: photoComplete,
      inspectionStatus: inspectionStatus,
    );
  }
}

class CreateCscInspectionUseCase {
  final CscRepository repository;

  CreateCscInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic cscId,
    dynamic masterCscId,
    required String inspectionStatus,
    required String inspectionDate,
    required String inspectionOfficer,
    File? inspectionPhoto,
    String? remarks,
  }) {
    return repository.createCscInspection(
      cscId: cscId,
      masterCscId: masterCscId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      inspectionOfficer: inspectionOfficer,
      inspectionPhoto: inspectionPhoto,
      remarks: remarks,
    );
  }
}

class UpdateCscInspectionUseCase {
  final CscRepository repository;

  UpdateCscInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic id,
    dynamic cscId,
    dynamic masterCscId,
    required String inspectionStatus,
    required String inspectionDate,
    File? inspectionPhoto,
    String? remarks,
  }) {
    return repository.updateCscInspection(
      id: id,
      cscId: cscId,
      masterCscId: masterCscId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      inspectionPhoto: inspectionPhoto,
      remarks: remarks,
    );
  }
}

class UpdateCscUseCase {
  final CscRepository repository;

  UpdateCscUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic id,
    dynamic masterCscId,
    dynamic workerId,
    required String inspectionDate,
    required int isActive,
    required String latitude,
    required String longitude,
  }) {
    return repository.updateCsc(
      id: id,
      masterCscId: masterCscId,
      workerId: workerId,
      inspectionDate: inspectionDate,
      isActive: isActive,
      latitude: latitude,
      longitude: longitude,
    );
  }
}

class GetCscInspectionsUseCase {
  final CscRepository repository;

  GetCscInspectionsUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? status,
  }) {
    return repository.getCscInspections(
      page: page,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      status: status,
    );
  }
}
