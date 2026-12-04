import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/pwmu_inspection_entity.dart';
import '../entities/pwmu_inspection_form_data_entity.dart';

abstract class PwmuInspectionsRepository {
  Future<Result<PwmuInspectionListResponseEntity>> getPwmuInspections({
    int page = 1,
    String? status,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? fromDate,
    String? toDate,
    String? search,
  });

  Future<Result<PwmuInspectionFormDataEntity>> getInspectionFormData();

  Future<Result<Map<String, dynamic>>> getInspectionEditData(int id);

  Future<Result<Map<String, dynamic>>> createInspection({
    required int pwmuUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> updateInspection({
    required int id,
    required int pwmuUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> deleteInspection(int id);
}
