import 'dart:io';

import '../../../../core/network/result.dart';
import '../../domain/entities/segregation_shed_inspection_entity.dart';
import '../../domain/entities/segregation_shed_operation_entity.dart';
import '../../domain/repositories/segregation_shed_repository.dart';
import '../datasources/segregation_shed_datasource.dart';

class SegregationShedRepositoryImpl implements SegregationShedRepository {
  final SegregationShedDataSource dataSource;

  SegregationShedRepositoryImpl({required this.dataSource});

  @override
  Future<Result<SegregationShedListResult>> getSegregationShedOperations({
    int page = 1,
    SegregationShedFilter? filter,
  }) {
    return dataSource.getSegregationShedOperations(page: page, filter: filter);
  }

  @override
  Future<Result<SegregationShedFormData>> getCreateFormData() {
    return dataSource.getCreateFormData();
  }

  @override
  Future<Result<Map<String, dynamic>>> getEditFormData(int id) {
    return dataSource.getEditFormData(id);
  }

  @override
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
  }) {
    return dataSource.createSegregationShedOperation(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      operationDate: operationDate,
      totalWeight: totalWeight,
      shedUnitId: shedUnitId,
      compostUnitId: compostUnitId,
      compostOperationId: compostOperationId,
      wetWasteWeight: wetWasteWeight,
      dryWasteWeight: dryWasteWeight,
      plasticWasteWeight: plasticWasteWeight,
      sanitaryWasteWeight: sanitaryWasteWeight,
      electronicWasteWeight: electronicWasteWeight,
      activeMode: activeMode,
      plasticBottlesWeight: plasticBottlesWeight,
      plasticCoversWeight: plasticCoversWeight,
      milkCoverWeight: milkCoverWeight,
      cardBoardWeight: cardBoardWeight,
      othersWeight: othersWeight,
      mccUnitId: mccUnitId,
      mccWeight: mccWeight,
      vermicompostUnitId: vermicompostUnitId,
      vermicompostWeight: vermicompostWeight,
      pwmuId: pwmuId,
      pwmuWeight: pwmuWeight,
      otherUnitId: otherUnitId,
      otherWeight: otherWeight,
      pitNumber: pitNumber,
      pitWeightEntry: pitWeightEntry,
      workerId: workerId,
      status: status,
      operationalStatusId: operationalStatusId,
      remarks: remarks,
      photos: photos,
      pitPhotos: pitPhotos,
    );
  }

  @override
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
  }) {
    return dataSource.updateSegregationShedOperation(
      id: id,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      operationDate: operationDate,
      totalWeight: totalWeight,
      shedUnitId: shedUnitId,
      compostUnitId: compostUnitId,
      compostOperationId: compostOperationId,
      wetWasteWeight: wetWasteWeight,
      dryWasteWeight: dryWasteWeight,
      plasticWasteWeight: plasticWasteWeight,
      sanitaryWasteWeight: sanitaryWasteWeight,
      electronicWasteWeight: electronicWasteWeight,
      activeMode: activeMode,
      plasticBottlesWeight: plasticBottlesWeight,
      plasticCoversWeight: plasticCoversWeight,
      milkCoverWeight: milkCoverWeight,
      cardBoardWeight: cardBoardWeight,
      othersWeight: othersWeight,
      mccUnitId: mccUnitId,
      mccWeight: mccWeight,
      vermicompostUnitId: vermicompostUnitId,
      vermicompostWeight: vermicompostWeight,
      pwmuId: pwmuId,
      pwmuWeight: pwmuWeight,
      otherUnitId: otherUnitId,
      otherWeight: otherWeight,
      pitNumber: pitNumber,
      pitWeightEntry: pitWeightEntry,
      workerId: workerId,
      status: status,
      operationalStatusId: operationalStatusId,
      remarks: remarks,
      photos: photos,
      pitPhotos: pitPhotos,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> deleteSegregationShedOperation(int id) {
    return dataSource.deleteSegregationShedOperation(id);
  }

  @override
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
  }) {
    return dataSource.getSegregationShedInspections(
      page: page,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      inspectionStatus: inspectionStatus,
      fromDate: fromDate,
      toDate: toDate,
      segregationShedUnitId: segregationShedUnitId,
      operationId: operationId,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> submitSegregationShedInspection({
    dynamic inspectionId,
    dynamic segregationShedUnitId,
    dynamic operationId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  }) {
    return dataSource.submitSegregationShedInspection(
      inspectionId: inspectionId,
      segregationShedUnitId: segregationShedUnitId,
      operationId: operationId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      photo: photo,
      remarks: remarks,
    );
  }
}
