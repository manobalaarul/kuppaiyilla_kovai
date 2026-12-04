import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/mcc_inspection_entity.dart';
import '../entities/mcc_inspection_form_data_entity.dart';

abstract class MccInspectionsRepository {
  Future<Result<MccInspectionListResponseEntity>> getMccInspections({
    int page = 1,
    String? status,
    String? search,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? fromDate,
    String? toDate,
  });

  Future<Result<MccInspectionFormDataEntity>> getMccInspectionFormData();

  Future<Result<MccInspectionFormDataEntity>> getMccInspectionEditData(int id);

  Future<Result<Map<String, dynamic>>> createMccInspection({
    required int mccUnitId,
    required String inspectionDate,
    required String inspectionStatus,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> updateMccInspection({
    required int id,
    required int mccUnitId,
    required String inspectionDate,
    required String inspectionStatus,
    String? remarks,
    File? photo,
  });

  Future<Result<bool>> deleteMccInspection(int id);
}
