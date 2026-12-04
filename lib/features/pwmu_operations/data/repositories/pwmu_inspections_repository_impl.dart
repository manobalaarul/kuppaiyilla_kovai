import 'dart:io';

import '../../../../core/network/result.dart';
import '../../domain/entities/pwmu_inspection_entity.dart';
import '../../domain/entities/pwmu_inspection_form_data_entity.dart';
import '../../domain/repositories/pwmu_inspections_repository.dart';
import '../datasources/pwmu_inspections_datasource.dart';

class PwmuInspectionsRepositoryImpl implements PwmuInspectionsRepository {
  final PwmuInspectionsDataSource dataSource;

  PwmuInspectionsRepositoryImpl({required this.dataSource});

  @override
  Future<Result<PwmuInspectionListResponseEntity>> getPwmuInspections({
    int page = 1,
    String? status,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? fromDate,
    String? toDate,
    String? search,
  }) {
    return dataSource.getPwmuInspections(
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
  Future<Result<PwmuInspectionFormDataEntity>> getInspectionFormData() {
    return dataSource.getInspectionFormData();
  }

  @override
  Future<Result<Map<String, dynamic>>> getInspectionEditData(int id) {
    return dataSource.getInspectionEditData(id);
  }

  @override
  Future<Result<Map<String, dynamic>>> createInspection({
    required int pwmuUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) {
    return dataSource.createInspection(
      pwmuUnitId: pwmuUnitId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      remarks: remarks,
      photo: photo,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> updateInspection({
    required int id,
    required int pwmuUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) {
    return dataSource.updateInspection(
      id: id,
      pwmuUnitId: pwmuUnitId,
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
