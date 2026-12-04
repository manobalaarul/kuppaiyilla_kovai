import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/csc_entity.dart';

abstract class CscRepository {
  Future<Result<List<CscEntity>>> getCscList({int page = 1});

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
  });

  Future<Result<Map<String, dynamic>>> createCscInspection({
    required dynamic cscId,
    dynamic masterCscId,
    required String inspectionStatus,
    required String inspectionDate,
    required String inspectionOfficer,
    File? inspectionPhoto,
    String? remarks,
  });

  Future<Result<Map<String, dynamic>>> updateCscInspection({
    required dynamic id,
    dynamic cscId,
    dynamic masterCscId,
    required String inspectionStatus,
    required String inspectionDate,
    File? inspectionPhoto,
    String? remarks,
  });

  Future<Result<Map<String, dynamic>>> updateCsc({
    required dynamic id,
    dynamic masterCscId,
    dynamic workerId,
    required String inspectionDate,
    required int isActive,
    required String latitude,
    required String longitude,
  });

  Future<Result<Map<String, dynamic>>> getCscInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? status,
  });
}
