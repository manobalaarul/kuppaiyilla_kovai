import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/pwmu_inspection_entity.dart';
import '../entities/pwmu_inspection_form_data_entity.dart';
import '../repositories/pwmu_inspections_repository.dart';

class GetPwmuInspectionsUseCase {
  final PwmuInspectionsRepository repository;

  GetPwmuInspectionsUseCase(this.repository);

  Future<Result<PwmuInspectionListResponseEntity>> call({
    int page = 1,
    String? status,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? fromDate,
    String? toDate,
    String? search,
  }) {
    return repository.getPwmuInspections(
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
}

class GetPwmuInspectionFormDataUseCase {
  final PwmuInspectionsRepository repository;

  GetPwmuInspectionFormDataUseCase(this.repository);

  Future<Result<PwmuInspectionFormDataEntity>> call() {
    return repository.getInspectionFormData();
  }
}

class GetPwmuInspectionEditDataUseCase {
  final PwmuInspectionsRepository repository;

  GetPwmuInspectionEditDataUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call(int id) {
    return repository.getInspectionEditData(id);
  }
}

class CreatePwmuInspectionUseCase {
  final PwmuInspectionsRepository repository;

  CreatePwmuInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required int pwmuUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) {
    return repository.createInspection(
      pwmuUnitId: pwmuUnitId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      remarks: remarks,
      photo: photo,
    );
  }
}

class UpdatePwmuInspectionUseCase {
  final PwmuInspectionsRepository repository;

  UpdatePwmuInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required int id,
    required int pwmuUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) {
    return repository.updateInspection(
      id: id,
      pwmuUnitId: pwmuUnitId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      remarks: remarks,
      photo: photo,
    );
  }
}

class DeletePwmuInspectionUseCase {
  final PwmuInspectionsRepository repository;

  DeletePwmuInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call(int id) {
    return repository.deleteInspection(id);
  }
}
