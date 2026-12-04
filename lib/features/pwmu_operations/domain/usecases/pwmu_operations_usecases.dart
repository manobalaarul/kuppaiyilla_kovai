import 'dart:io';

import '../../../../core/network/result.dart';
import '../../data/models/pwmu_form_data_model.dart';
import '../entities/pwmu_operation_entity.dart';
import '../repositories/pwmu_operations_repository.dart';

class GetPwmuOperationsUseCase {
  final PwmuOperationsRepository repository;

  GetPwmuOperationsUseCase(this.repository);

  Future<Result<List<PwmuOperationEntity>>> call({int page = 1}) {
    return repository.getPwmuOperations(page: page);
  }
}

class GetPwmuFormDataUseCase {
  final PwmuOperationsRepository repository;

  GetPwmuFormDataUseCase(this.repository);

  Future<Result<PwmuDropdownsModel>> call() {
    return repository.getPwmuFormData();
  }
}

class GetPwmuEditDataUseCase {
  final PwmuOperationsRepository repository;

  GetPwmuEditDataUseCase(this.repository);

  Future<Result<PwmuEditDataModel>> call(int id) {
    return repository.getPwmuEditData(id);
  }
}

class CreatePwmuOperationUseCase {
  final PwmuOperationsRepository repository;

  CreatePwmuOperationUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String pwmuUnitId,
    required String operationDate,
    required String materialType,
    required double totalWeight,
    required double shedWeight,
    dynamic workerId,
    dynamic compostUnitId,
    required String status,
    String? remarks,
    double? balanceWeight,
    String? machineDate,
    List<File> photos = const [],
  }) {
    return repository.createPwmuOperation(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      pwmuUnitId: pwmuUnitId,
      operationDate: operationDate,
      materialType: materialType,
      totalWeight: totalWeight,
      shedWeight: shedWeight,
      workerId: workerId,
      compostUnitId: compostUnitId,
      status: status,
      remarks: remarks,
      balanceWeight: balanceWeight,
      machineDate: machineDate,
      photos: photos,
    );
  }
}

class UpdatePwmuOperationUseCase {
  final PwmuOperationsRepository repository;

  UpdatePwmuOperationUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call({
    required int id,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? pwmuUnitId,
    String? operationDate,
    String? machineDate,
    required String materialType,
    required double totalWeight,
    required double shedWeight,
    double? balanceWeight,
    dynamic workerId,
    dynamic compostUnitId,
    required String status,
    String? remarks,
    double? plasticOpeningStock,
    double? plasticCurrentStock,
    double? recycledOpeningStock,
    double? recycledCurrentStock,
    double? otherOpeningStock,
    double? otherCurrentStock,
    dynamic existingPhotos,
    List<File> photos = const [],
  }) {
    return repository.updatePwmuOperation(
      id: id,
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      pwmuUnitId: pwmuUnitId,
      operationDate: operationDate,
      machineDate: machineDate,
      materialType: materialType,
      totalWeight: totalWeight,
      shedWeight: shedWeight,
      balanceWeight: balanceWeight,
      workerId: workerId,
      compostUnitId: compostUnitId,
      status: status,
      remarks: remarks,
      plasticOpeningStock: plasticOpeningStock,
      plasticCurrentStock: plasticCurrentStock,
      recycledOpeningStock: recycledOpeningStock,
      recycledCurrentStock: recycledCurrentStock,
      otherOpeningStock: otherOpeningStock,
      otherCurrentStock: otherCurrentStock,
      existingPhotos: existingPhotos,
      photos: photos,
    );
  }
}

class DeletePwmuOperationUseCase {
  final PwmuOperationsRepository repository;

  DeletePwmuOperationUseCase(this.repository);

  Future<Result<Map<String, dynamic>>> call(int id) {
    return repository.deletePwmuOperation(id);
  }
}
