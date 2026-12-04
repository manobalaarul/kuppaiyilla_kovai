import 'dart:io';

import '../../../../core/network/result.dart';
import '../../domain/entities/csc_entity.dart';
import '../../domain/repositories/csc_repository.dart';
import '../datasources/csc_datasource.dart';

class CscRepositoryImpl implements CscRepository {
  final CscDataSource dataSource;

  CscRepositoryImpl({required this.dataSource});

  @override
  Future<Result<List<CscEntity>>> getCscList({int page = 1}) {
    return dataSource.getCscList(page: page);
  }

  @override
  Future<Result<Map<String, dynamic>>> createCsc({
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
    return dataSource.createCsc(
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

  @override
  Future<Result<Map<String, dynamic>>> createCscInspection({
    required dynamic cscId,
    dynamic masterCscId,
    required String inspectionStatus,
    required String inspectionDate,
    required String inspectionOfficer,
    File? inspectionPhoto,
    String? remarks,
  }) {
    return dataSource.createCscInspection(
      cscId: cscId,
      masterCscId: masterCscId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      inspectionOfficer: inspectionOfficer,
      inspectionPhoto: inspectionPhoto,
      remarks: remarks,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> updateCscInspection({
    required dynamic id,
    dynamic cscId,
    dynamic masterCscId,
    required String inspectionStatus,
    required String inspectionDate,
    File? inspectionPhoto,
    String? remarks,
  }) {
    return dataSource.updateCscInspection(
      id: id,
      cscId: cscId,
      masterCscId: masterCscId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      inspectionPhoto: inspectionPhoto,
      remarks: remarks,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> updateCsc({
    required dynamic id,
    dynamic masterCscId,
    dynamic workerId,
    required String inspectionDate,
    required int isActive,
    required String latitude,
    required String longitude,
  }) {
    return dataSource.updateCsc(
      id: id,
      masterCscId: masterCscId,
      workerId: workerId,
      inspectionDate: inspectionDate,
      isActive: isActive,
      latitude: latitude,
      longitude: longitude,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> getCscInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? status,
  }) {
    return dataSource.getCscInspections(
      page: page,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      status: status,
    );
  }
}
