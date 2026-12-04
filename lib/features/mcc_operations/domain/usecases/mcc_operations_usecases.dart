import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/mcc_operation_entity.dart';
import '../repositories/mcc_operations_repository.dart';

class GetMccOperationsUseCase {
  final MccOperationsRepository repository;

  GetMccOperationsUseCase(this.repository);

  Future<Result<MccOperationsResultData>> call({
    int page = 1,
    MccOperationFilter? filter,
  }) {
    return repository.getMccOperations(page: page, filter: filter);
  }
}

class CreateMccOperationUseCase {
  final MccOperationsRepository repository;

  CreateMccOperationUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic mccId,
    dynamic shedUnitId,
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
    return repository.createMccOperation(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      mccId: mccId,
      shedUnitId: shedUnitId,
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

class ConfirmMccReceiptUseCase {
  final MccOperationsRepository repository;

  ConfirmMccReceiptUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required int operationId,
    required bool isReceived,
    String sourceType = 'compost',
  }) {
    return repository.confirmReceipt(
      operationId: operationId,
      isReceived: isReceived,
      sourceType: sourceType,
    );
  }
}

