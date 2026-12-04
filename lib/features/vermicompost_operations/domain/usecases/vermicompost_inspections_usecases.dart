import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/vermicompost_inspection_entity.dart';
import '../entities/vermicompost_inspection_form_data_entity.dart';
import '../repositories/vermicompost_inspections_repository.dart';

class GetVermicompostInspectionsUseCase {
  final VermicompostInspectionsRepository repository;

  GetVermicompostInspectionsUseCase(this.repository);

  Future<Result<VermicompostInspectionListResponseEntity>> call({
    int page = 1,
    String? status,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? fromDate,
    String? toDate,
    String? search,
  }) {
    return repository.getVermicompostInspections(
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

class GetVermicompostInspectionFormDataUseCase {
  final VermicompostInspectionsRepository repository;

  GetVermicompostInspectionFormDataUseCase(this.repository);

  Future<Result<VermicompostInspectionFormDataEntity>> call() {
    return repository.getInspectionFormData();
  }
}

class GetVermicompostInspectionEditDataUseCase {
  final VermicompostInspectionsRepository repository;

  GetVermicompostInspectionEditDataUseCase(this.repository);

  Future<Result<VermicompostInspectionFormDataEntity>> call(int id) {
    return repository.getInspectionEditData(id);
  }
}

class CreateVermicompostInspectionUseCase {
  final VermicompostInspectionsRepository repository;

  CreateVermicompostInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required int vermicompostUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) {
    return repository.createInspection(
      vermicompostUnitId: vermicompostUnitId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      remarks: remarks,
      photo: photo,
    );
  }
}

class UpdateVermicompostInspectionUseCase {
  final VermicompostInspectionsRepository repository;

  UpdateVermicompostInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required int id,
    required int vermicompostUnitId,
    required String inspectionStatus,
    required String inspectionDate,
    String? remarks,
    File? photo,
  }) {
    return repository.updateInspection(
      id: id,
      vermicompostUnitId: vermicompostUnitId,
      inspectionStatus: inspectionStatus,
      inspectionDate: inspectionDate,
      remarks: remarks,
      photo: photo,
    );
  }
}

class DeleteVermicompostInspectionUseCase {
  final VermicompostInspectionsRepository repository;

  DeleteVermicompostInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call(int id) {
    return repository.deleteInspection(id);
  }
}
