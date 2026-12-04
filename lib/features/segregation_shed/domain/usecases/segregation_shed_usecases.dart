import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/segregation_shed_inspection_entity.dart';
import '../entities/segregation_shed_operation_entity.dart';
import '../repositories/segregation_shed_repository.dart';

class GetSegregationShedOperationsUseCase {
  final SegregationShedRepository repository;

  GetSegregationShedOperationsUseCase(this.repository);

  Future<Result<SegregationShedListResult>> call({
    int page = 1,
    SegregationShedFilter? filter,
  }) {
    return repository.getSegregationShedOperations(page: page, filter: filter);
  }
}

class GetSegregationShedFormDataUseCase {
  final SegregationShedRepository repository;

  GetSegregationShedFormDataUseCase(this.repository);

  Future<Result<SegregationShedFormData>> call() {
    return repository.getCreateFormData();
  }

  Future<Result<Map<String, dynamic>>> getEditData(int id) {
    return repository.getEditFormData(id);
  }
}

class CreateSegregationShedOperationUseCase {
  final SegregationShedRepository repository;

  CreateSegregationShedOperationUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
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
    return repository.createSegregationShedOperation(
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
}

class UpdateSegregationShedOperationUseCase {
  final SegregationShedRepository repository;

  UpdateSegregationShedOperationUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required int id,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic scshUnitId,
    dynamic shedUnitId,
    dynamic compostUnitId,
    dynamic compostOperationId,
    required String operationDate,
    required double totalWeight,
    double? totalWeightKg,
    double? wetWasteSplit,
    double? dryWasteSplit,
    double? plasticWasteSplit,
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
    List<dynamic>? teamMembers,
    dynamic mccId,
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
    dynamic plasticUnitId,
    double plasticWeight = 0.0,
    double balanceWeight = 0.0,
    required String status,
    int operationalStatusId = 1,
    String? remarks,
    dynamic existingPhotos,
    List<File> photos = const [],
    List<File> pitPhotos = const [],
  }) {
    return repository.updateSegregationShedOperation(
      id: id,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      operationDate: operationDate,
      totalWeight: totalWeight,
      shedUnitId: shedUnitId ?? scshUnitId,
      compostUnitId: compostUnitId,
      compostOperationId: compostOperationId,
      wetWasteWeight: wetWasteWeight > 0 ? wetWasteWeight : (wetWasteSplit ?? 0.0),
      dryWasteWeight: dryWasteWeight > 0 ? dryWasteWeight : (dryWasteSplit ?? 0.0),
      plasticWasteWeight: plasticWasteWeight > 0
          ? plasticWasteWeight
          : (plasticWasteSplit ?? plasticWeight),
      sanitaryWasteWeight: sanitaryWasteWeight,
      electronicWasteWeight: electronicWasteWeight,
      activeMode: activeMode,
      plasticBottlesWeight: plasticBottlesWeight,
      plasticCoversWeight: plasticCoversWeight,
      milkCoverWeight: milkCoverWeight,
      cardBoardWeight: cardBoardWeight,
      othersWeight: othersWeight,
      mccUnitId: mccUnitId ?? mccId,
      mccWeight: mccWeight,
      vermicompostUnitId: vermicompostUnitId,
      vermicompostWeight: vermicompostWeight,
      pwmuId: pwmuId ?? plasticUnitId,
      pwmuWeight: pwmuWeight > 0 ? pwmuWeight : plasticWeight,
      otherUnitId: otherUnitId,
      otherWeight: otherWeight,
      pitNumber: pitNumber,
      pitWeightEntry: pitWeightEntry,
      workerId: workerId ?? (teamMembers != null && teamMembers.isNotEmpty ? teamMembers.first : null),
      status: status,
      operationalStatusId: operationalStatusId,
      remarks: remarks,
      photos: photos,
      pitPhotos: pitPhotos,
    );
  }
}

class DeleteSegregationShedOperationUseCase {
  final SegregationShedRepository repository;

  DeleteSegregationShedOperationUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call(int id) {
    return repository.deleteSegregationShedOperation(id);
  }
}

class GetSegregationShedInspectionsUseCase {
  final SegregationShedRepository repository;

  GetSegregationShedInspectionsUseCase(this.repository);

  Future<Result<List<SegregationShedInspectionEntity>>> call({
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
    return repository.getSegregationShedInspections(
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
}

class SubmitSegregationShedInspectionUseCase {
  final SegregationShedRepository repository;

  SubmitSegregationShedInspectionUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    dynamic inspectionId,
    dynamic segregationShedUnitId,
    dynamic operationId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  }) {
    return repository.submitSegregationShedInspection(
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
