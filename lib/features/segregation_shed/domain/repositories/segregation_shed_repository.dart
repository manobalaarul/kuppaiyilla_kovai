import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/segregation_shed_inspection_entity.dart';
import '../entities/segregation_shed_operation_entity.dart';

abstract class SegregationShedRepository {
  Future<Result<SegregationShedListResult>> getSegregationShedOperations({
    int page = 1,
    SegregationShedFilter? filter,
  });

  Future<Result<SegregationShedFormData>> getCreateFormData();

  Future<Result<Map<String, dynamic>>> getEditFormData(int id);

  Future<Result<Map<String, dynamic>>> createSegregationShedOperation({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String operationDate,
    required double totalWeight,
    dynamic shedUnitId,
    dynamic compostUnitId,
    dynamic compostOperationId,
    double wetWasteWeight = 0.0,
    double dryWasteWeight = 0.0,
    double plasticWasteWeight = 0.0,
    double sanitaryWasteWeight = 0.0,
    double electronicWasteWeight = 0.0,
    String activeMode = 'categorization',
    double plasticBottlesWeight = 0.0,
    double plasticCoversWeight = 0.0,
    double milkCoverWeight = 0.0,
    double cardBoardWeight = 0.0,
    double othersWeight = 0.0,
    dynamic mccUnitId,
    double mccWeight = 0.0,
    dynamic vermicompostUnitId,
    double vermicompostWeight = 0.0,
    dynamic pwmuId,
    double pwmuWeight = 0.0,
    dynamic otherUnitId,
    double otherWeight = 0.0,
    int? pitNumber,
    double? pitWeightEntry,
    dynamic workerId,
    String status = 'open',
    int operationalStatusId = 1,
    String? remarks,
    List<File> photos = const [],
    List<File> pitPhotos = const [],
  });

  Future<Result<Map<String, dynamic>>> updateSegregationShedOperation({
    required int id,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    required String operationDate,
    required double totalWeight,
    dynamic shedUnitId,
    dynamic compostUnitId,
    dynamic compostOperationId,
    double wetWasteWeight = 0.0,
    double dryWasteWeight = 0.0,
    double plasticWasteWeight = 0.0,
    double sanitaryWasteWeight = 0.0,
    double electronicWasteWeight = 0.0,
    String activeMode = 'categorization',
    double plasticBottlesWeight = 0.0,
    double plasticCoversWeight = 0.0,
    double milkCoverWeight = 0.0,
    double cardBoardWeight = 0.0,
    double othersWeight = 0.0,
    dynamic mccUnitId,
    double mccWeight = 0.0,
    dynamic vermicompostUnitId,
    double vermicompostWeight = 0.0,
    dynamic pwmuId,
    double pwmuWeight = 0.0,
    dynamic otherUnitId,
    double otherWeight = 0.0,
    int? pitNumber,
    double? pitWeightEntry,
    dynamic workerId,
    String status = 'open',
    int operationalStatusId = 1,
    String? remarks,
    List<File> photos = const [],
    List<File> pitPhotos = const [],
  });

  Future<Result<Map<String, dynamic>>> deleteSegregationShedOperation(int id);

  Future<Result<List<SegregationShedInspectionEntity>>>
  getSegregationShedInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic segregationShedUnitId,
    dynamic operationId,
  });

  Future<Result<Map<String, dynamic>>> submitSegregationShedInspection({
    dynamic inspectionId,
    dynamic segregationShedUnitId,
    dynamic operationId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  });
}
