import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/compost_create_form_data.dart';
import '../entities/compost_operation_entity.dart';
import '../entities/compost_unit_inspection_entity.dart';
import '../repositories/compost_operations_repository.dart';

class GetCompostOperationsUseCase {
  final CompostOperationsRepository repository;

  GetCompostOperationsUseCase(this.repository);

  Future<Result<List<CompostOperationEntity>>> call({int page = 1}) {
    return repository.getCompostOperations(page: page);
  }
}

class GetCompostCreateFormDataUseCase {
  final CompostOperationsRepository repository;

  GetCompostCreateFormDataUseCase(this.repository);

  Future<Result<CompostCreateFormData>> call() {
    return repository.getCompostCreateFormData();
  }
}

class DistrictProcessingUnits {
  final List<ProcessingUnitOption> mccUnits;
  final List<ProcessingUnitOption> pwmuUnits;
  final List<ProcessingUnitOption> segregationUnits;
  final List<ProcessingUnitOption> vermicompostUnits;
  final List<ProcessingUnitOption> otherUnits;

  const DistrictProcessingUnits({
    this.mccUnits = const [],
    this.pwmuUnits = const [],
    this.segregationUnits = const [],
    this.vermicompostUnits = const [],
    this.otherUnits = const [],
  });
}

class GetProcessingUnitsByDistrictUseCase {
  final CompostOperationsRepository repository;

  GetProcessingUnitsByDistrictUseCase(this.repository);

  Future<DistrictProcessingUnits> call(String districtCode) async {
    final mccFuture = repository.getMccUnits(districtCode);
    final pwmuFuture = repository.getPwmuUnits(districtCode);
    final segFuture = repository.getSegregationUnits(districtCode);
    final vermiFuture = repository.getVermicompostUnits(districtCode);
    final otherFuture = repository.getOtherUnits(districtCode);

    final results = await Future.wait([
      mccFuture,
      pwmuFuture,
      segFuture,
      vermiFuture,
      otherFuture,
    ]);

    List<ProcessingUnitOption> extract(Result<List<ProcessingUnitOption>> r) {
      if (r is Success<List<ProcessingUnitOption>>) {
        return r.data;
      }
      return [];
    }

    return DistrictProcessingUnits(
      mccUnits: extract(results[0]),
      pwmuUnits: extract(results[1]),
      segregationUnits: extract(results[2]),
      vermicompostUnits: extract(results[3]),
      otherUnits: extract(results[4]),
    );
  }
}

class UpdateCompostOperationUseCase {
  final CompostOperationsRepository repository;

  UpdateCompostOperationUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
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
  }) {
    return repository.updateCompostOperation(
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
}

class DeleteCompostOperationUseCase {
  final CompostOperationsRepository repository;

  DeleteCompostOperationUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call(int id) {
    return repository.deleteCompostOperation(id);
  }
}

class GetCompostUnitInspectionsUseCase {
  final CompostOperationsRepository repository;

  GetCompostUnitInspectionsUseCase(this.repository);

  Future<Result<List<CompostUnitInspectionEntity>>> call({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic operationId,
  }) {
    return repository.getCompostUnitInspections(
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
}

class SubmitCompostUnitInspectionUseCase {
  final CompostOperationsRepository repository;

  SubmitCompostUnitInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required dynamic operationId,
    dynamic inspectionId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
    String returnTo = 'inspection_list',
  }) {
    return repository.submitCompostUnitInspection(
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


