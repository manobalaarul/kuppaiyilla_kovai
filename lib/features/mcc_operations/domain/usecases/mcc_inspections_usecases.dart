import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/mcc_inspection_entity.dart';
import '../entities/mcc_inspection_form_data_entity.dart';
import '../repositories/mcc_inspections_repository.dart';

class GetMccInspectionsUseCase {
  final MccInspectionsRepository repository;

  GetMccInspectionsUseCase(this.repository);

  Future<Result<MccInspectionListResponseEntity>> call({
    int page = 1,
    String? status,
    String? search,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? fromDate,
    String? toDate,
  }) {
    return repository.getMccInspections(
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
}

class GetMccInspectionFormDataUseCase {
  final MccInspectionsRepository repository;

  GetMccInspectionFormDataUseCase(this.repository);

  Future<Result<MccInspectionFormDataEntity>> call() {
    return repository.getMccInspectionFormData();
  }
}

class GetMccInspectionEditDataUseCase {
  final MccInspectionsRepository repository;

  GetMccInspectionEditDataUseCase(this.repository);

  Future<Result<MccInspectionFormDataEntity>> call(int id) {
    return repository.getMccInspectionEditData(id);
  }
}

class CreateMccInspectionUseCase {
  final MccInspectionsRepository repository;

  CreateMccInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required int mccUnitId,
    required String inspectionDate,
    required String inspectionStatus,
    String? remarks,
    File? photo,
  }) {
    return repository.createMccInspection(
      mccUnitId: mccUnitId,
      inspectionDate: inspectionDate,
      inspectionStatus: inspectionStatus,
      remarks: remarks,
      photo: photo,
    );
  }
}

class UpdateMccInspectionUseCase {
  final MccInspectionsRepository repository;

  UpdateMccInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required int id,
    required int mccUnitId,
    required String inspectionDate,
    required String inspectionStatus,
    String? remarks,
    File? photo,
  }) {
    return repository.updateMccInspection(
      id: id,
      mccUnitId: mccUnitId,
      inspectionDate: inspectionDate,
      inspectionStatus: inspectionStatus,
      remarks: remarks,
      photo: photo,
    );
  }
}

class DeleteMccInspectionUseCase {
  final MccInspectionsRepository repository;

  DeleteMccInspectionUseCase(this.repository);

  Future<Result<bool>> call(int id) {
    return repository.deleteMccInspection(id);
  }
}
