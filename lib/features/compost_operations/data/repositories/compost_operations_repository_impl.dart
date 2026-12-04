import 'dart:io';

import '../../../../core/network/result.dart';
import '../../domain/entities/compost_create_form_data.dart';
import '../../domain/entities/compost_operation_entity.dart';
import '../../domain/entities/compost_unit_inspection_entity.dart';
import '../../domain/repositories/compost_operations_repository.dart';
import '../datasources/compost_operations_datasource.dart';

class CompostOperationsRepositoryImpl implements CompostOperationsRepository {
  final CompostOperationsDataSource dataSource;

  CompostOperationsRepositoryImpl({required this.dataSource});

  @override
  Future<Result<List<CompostOperationEntity>>> getCompostOperations({
    int page = 1,
  }) async {
    return await dataSource.getCompostOperations(page: page);
  }

  @override
  Future<Result<CompostCreateFormData>> getCompostCreateFormData() async {
    return await dataSource.getCompostCreateFormData();
  }

  @override
  Future<Result<List<ProcessingUnitOption>>> getMccUnits(
    String districtCode,
  ) async {
    return await dataSource.getMccUnits(districtCode);
  }

  @override
  Future<Result<List<ProcessingUnitOption>>> getPwmuUnits(
    String districtCode,
  ) async {
    return await dataSource.getPwmuUnits(districtCode);
  }

  @override
  Future<Result<List<ProcessingUnitOption>>> getSegregationUnits(
    String districtCode,
  ) async {
    return await dataSource.getSegregationUnits(districtCode);
  }

  @override
  Future<Result<List<ProcessingUnitOption>>> getVermicompostUnits(
    String districtCode,
  ) async {
    return await dataSource.getVermicompostUnits(districtCode);
  }

  @override
  Future<Result<List<ProcessingUnitOption>>> getOtherUnits(
    String districtCode,
  ) async {
    return await dataSource.getOtherUnits(districtCode);
  }

  @override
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
  }) async {
    return await dataSource.updateCompostOperation(
      id: id,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      compostUnitId: compostUnitId,
      wetWaste: wetWaste,
      dryWaste: dryWaste,
      plasticWaste: plasticWaste,
      sanitaryWaste: sanitaryWaste,
      electronicWaste: electronicWaste,
      totalWeightKg: totalWeightKg,
      existingPhotos: existingPhotos,
      mccUnitId: mccUnitId,
      segregationUnitId: segregationUnitId,
      vermicompostUnitId: vermicompostUnitId,
      plasticUnitId: plasticUnitId,
      otherUnitId: otherUnitId,
      mccWeight: mccWeight,
      segregationWeight: segregationWeight,
      vermicompostWeight: vermicompostWeight,
      plasticWeight: plasticWeight,
      otherWeight: otherWeight,
      balanceWeight: balanceWeight,
      processingMode: processingMode,
      pitNumber: pitNumber,
      compostStartDate: compostStartDate,
      operationalStatusId: operationalStatusId,
      dumpsiteId: dumpsiteId,
      dumpsiteWeight: dumpsiteWeight,
      remarks: remarks,
      status: status,
      photos: photos,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> deleteCompostOperation(int id) async {
    return await dataSource.deleteCompostOperation(id);
  }

  @override
  Future<Result<List<CompostUnitInspectionEntity>>> getCompostUnitInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic operationId,
  }) async {
    return await dataSource.getCompostUnitInspections(
      page: page,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      inspectionStatus: inspectionStatus,
      fromDate: fromDate,
      toDate: toDate,
      operationId: operationId,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> submitCompostUnitInspection({
    required dynamic operationId,
    dynamic inspectionId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
    String returnTo = 'inspection_list',
  }) async {
    return await dataSource.submitCompostUnitInspection(
      operationId: operationId,
      inspectionId: inspectionId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      photo: photo,
      remarks: remarks,
      returnTo: returnTo,
    );
  }
}

