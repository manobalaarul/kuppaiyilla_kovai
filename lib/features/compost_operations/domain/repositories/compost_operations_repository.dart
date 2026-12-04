import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/compost_create_form_data.dart';
import '../entities/compost_operation_entity.dart';
import '../entities/compost_unit_inspection_entity.dart';

abstract class CompostOperationsRepository {
  Future<Result<List<CompostOperationEntity>>> getCompostOperations({
    int page = 1,
  });

  Future<Result<List<CompostUnitInspectionEntity>>> getCompostUnitInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic operationId,
  });

  Future<Result<Map<String, dynamic>>> submitCompostUnitInspection({
    required dynamic operationId,
    dynamic inspectionId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
    String returnTo = 'inspection_list',
  });

  Future<Result<CompostCreateFormData>> getCompostCreateFormData();

  Future<Result<List<ProcessingUnitOption>>> getMccUnits(String districtCode);

  Future<Result<List<ProcessingUnitOption>>> getPwmuUnits(String districtCode);

  Future<Result<List<ProcessingUnitOption>>> getSegregationUnits(
    String districtCode,
  );

  Future<Result<List<ProcessingUnitOption>>> getVermicompostUnits(
    String districtCode,
  );

  Future<Result<List<ProcessingUnitOption>>> getOtherUnits(String districtCode);

  Future<Result<Map<String, dynamic>>> updateCompostOperation({
    required int id,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic compostUnitId,
    required double wetWaste,
    required double dryWaste,
    required double plasticWaste,
    required double sanitaryWaste,
    required double electronicWaste,
    double? totalWeightKg,
    dynamic existingPhotos,
    dynamic mccUnitId,
    dynamic segregationUnitId,
    dynamic vermicompostUnitId,
    dynamic plasticUnitId,
    dynamic otherUnitId,
    double? mccWeight,
    double? segregationWeight,
    double? vermicompostWeight,
    double? plasticWeight,
    double? otherWeight,
    double? balanceWeight,
    String processingMode = 'direct',
    int? pitNumber,
    String? compostStartDate,
    int operationalStatusId = 1,
    dynamic dumpsiteId,
    double? dumpsiteWeight,
    String? remarks,
    String status = 'N',
    List<File> photos = const [],
  });

  Future<Result<Map<String, dynamic>>> deleteCompostOperation(int id);
}

