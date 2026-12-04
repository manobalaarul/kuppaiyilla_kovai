import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/vermicompost_inspection_entity.dart';
import '../entities/vermicompost_inspection_form_data_entity.dart';

abstract class VermicompostInspectionsRepository {
  Future<Result<VermicompostInspectionListResponseEntity>>
      getVermicompostInspections({
    int page = 1,
    String? status,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? fromDate,
    String? toDate,
    String? search,
  });

  Future<Result<VermicompostInspectionFormDataEntity>> getInspectionFormData();

  Future<Result<VermicompostInspectionFormDataEntity>> getInspectionEditData(
    int id,
  );

  Future<Result<Map<String, dynamic>>> createInspection({
    required int vermicompostUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> updateInspection({
    required int id,
    required int vermicompostUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> deleteInspection(int id);
}
