import 'dart:io';

import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../domain/entities/mcc_inspection_entity.dart';
import '../../domain/entities/mcc_inspection_form_data_entity.dart';
import '../../domain/repositories/mcc_inspections_repository.dart';
import '../datasources/mcc_inspections_datasource.dart';

class MccInspectionsRepositoryImpl implements MccInspectionsRepository {
  final MccInspectionsDataSource dataSource;

  MccInspectionsRepositoryImpl({required this.dataSource});

  @override
  Future<Result<MccInspectionListResponseEntity>> getMccInspections({
    int page = 1,
    String? status,
    String? search,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? fromDate,
    String? toDate,
  }) async {
    return await dataSource.getMccInspections(
      page: page,
      status: status,
      search: search,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      fromDate: fromDate,
      toDate: toDate,
    );
  }

  @override
  Future<Result<MccInspectionFormDataEntity>> getMccInspectionFormData() async {
    return await dataSource.getInspectionFormData();
  }

  @override
  Future<Result<MccInspectionFormDataEntity>> getMccInspectionEditData(
    int id,
  ) async {
    return await dataSource.getInspectionEditData(id);
  }

  @override
  Future<Result<Map<String, dynamic>>> createMccInspection({
    required int mccUnitId,
    required String inspectionDate,
    required String inspectionStatus,
    String? remarks,
    File? photo,
  }) async {
    return await dataSource.createInspection(
      mccUnitId: mccUnitId,
      inspectionDate: inspectionDate,
      inspectionStatus: inspectionStatus,
      remarks: remarks,
      photo: photo,
    );
  }

  @override
  Future<Result<Map<String, dynamic>>> updateMccInspection({
    required int id,
    required int mccUnitId,
    required String inspectionDate,
    required String inspectionStatus,
    String? remarks,
    File? photo,
  }) async {
    return await dataSource.updateInspection(
      id: id,
      mccUnitId: mccUnitId,
      inspectionDate: inspectionDate,
      inspectionStatus: inspectionStatus,
      remarks: remarks,
      photo: photo,
    );
  }

  @override
  Future<Result<bool>> deleteMccInspection(int id) async {
    final res = await dataSource.deleteInspection(id);
    if (res is Success<Map<String, dynamic>>) {
      return const Success(true);
    } else if (res is FailureResult<Map<String, dynamic>>) {
      return FailureResult(res.failure);
    }
    return const FailureResult(ServerFailure('Failed to delete MCC inspection'));
  }
}
