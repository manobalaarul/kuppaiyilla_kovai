import 'dart:io';

import '../../../../core/network/result.dart';
import '../../domain/entities/vermicompost_inspection_entity.dart';
import '../../domain/entities/vermicompost_inspection_form_data_entity.dart';
import '../../domain/repositories/vermicompost_inspections_repository.dart';
import '../datasources/vermicompost_inspections_datasource.dart';

class VermicompostInspectionsRepositoryImpl
    implements VermicompostInspectionsRepository {
  final VermicompostInspectionsDataSource dataSource;

  VermicompostInspectionsRepositoryImpl({required this.dataSource});

  @override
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
  }) {
    return dataSource.getVermicompostInspections(
      page: page,
      status: status,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      fromDate: fromDate,
      toDate: toDate,
      search: search,
    );
  }

  @override
  Future<Result<VermicompostInspectionFormDataEntity>>
      getInspectionFormData() {
    return dataSource.getInspectionFormData();
  }

  @override
  Future<Result<VermicompostInspectionFormDataEntity>> getInspectionEditData(
    int id,
  ) {
    return dataSource.getInspectionEditData(id);
  }

  @override
  Future<Result<Map<String, dynamic>>> createInspection({
    required int vermicompostUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) {
    return dataSource.createInspection(
      vermicompostUnitId: vermicompostUnitId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      remarks: remarks,
      photo: photo,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> updateInspection({
    required int id,
    required int vermicompostUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) {
    return dataSource.updateInspection(
      id: id,
      vermicompostUnitId: vermicompostUnitId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      remarks: remarks,
      photo: photo,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> deleteInspection(int id) {
    return dataSource.deleteInspection(id);
  }
}
