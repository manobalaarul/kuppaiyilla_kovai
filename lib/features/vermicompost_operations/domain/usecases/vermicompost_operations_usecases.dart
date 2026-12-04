import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/vermicompost_operation_entity.dart';
import '../repositories/vermicompost_operations_repository.dart';

class GetVermicompostOperationsUseCase {
  final VermicompostOperationsRepository repository;

  GetVermicompostOperationsUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    int page = 1,
    VermicompostOperationFilter? filter,
  }) {
    return repository.getVermicompostOperations(page: page, filter: filter);
  }
}

class GetVermicompostCreateFormDataUseCase {
  final VermicompostOperationsRepository repository;

  GetVermicompostCreateFormDataUseCase(this.repository);

  Future<Result<VermicompostCreateFormData>> call({
    required dynamic vermicompostUnitId,
  }) {
    return repository.getVermicompostCreateFormData(
      vermicompostUnitId: vermicompostUnitId,
    );
  }
}

class CreateVermicompostOperationUseCase {
  final VermicompostOperationsRepository repository;

  CreateVermicompostOperationUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic vermicompostUnitId,
    dynamic compostUnitId,
    required String machineDate,
    required double totalWeight,
    required double shedWeight,
    required double balanceWeight,
    int? pitNumber,
    double? pitWeightEntry,
    String? remarks,
    List<File> photos = const [],
    List<File> pitPhotos = const [],
  }) {
    return repository.createVermicompostOperation(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      vermicompostUnitId: vermicompostUnitId,
      compostUnitId: compostUnitId,
      machineDate: machineDate,
      totalWeight: totalWeight,
      shedWeight: shedWeight,
      balanceWeight: balanceWeight,
      pitNumber: pitNumber,
      pitWeightEntry: pitWeightEntry,
      remarks: remarks,
      photos: photos,
      pitPhotos: pitPhotos,
    );
  }
}

class UpdateVermicompostOperationUseCase {
  final VermicompostOperationsRepository repository;

  UpdateVermicompostOperationUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required int id,
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic vermicompostUnitId,
    dynamic compostUnitId,
    required String machineDate,
    required double totalWeight,
    required double shedWeight,
    required double balanceWeight,
    int? pitNumber,
    double? pitWeightEntry,
    String? remarks,
    List<File> photos = const [],
    List<File> pitPhotos = const [],
  }) {
    return repository.updateVermicompostOperation(
      id: id,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      vermicompostUnitId: vermicompostUnitId,
      compostUnitId: compostUnitId,
      machineDate: machineDate,
      totalWeight: totalWeight,
      shedWeight: shedWeight,
      balanceWeight: balanceWeight,
      pitNumber: pitNumber,
      pitWeightEntry: pitWeightEntry,
      remarks: remarks,
      photos: photos,
      pitPhotos: pitPhotos,
    );
  }
}

class ConfirmVermicompostTransferUseCase {
  final VermicompostOperationsRepository repository;

  ConfirmVermicompostTransferUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required int transferId,
    required bool isConfirmed,
    String sourceType = 'shed',
  }) {
    return repository.confirmIncomingTransfer(
      transferId: transferId,
      isConfirmed: isConfirmed,
      sourceType: sourceType,
    );
  }
}
