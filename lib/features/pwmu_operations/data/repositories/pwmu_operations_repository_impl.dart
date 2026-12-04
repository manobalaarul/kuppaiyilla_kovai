import 'dart:io';

import '../../../../core/network/result.dart';
import '../../domain/entities/pwmu_operation_entity.dart';
import '../../domain/repositories/pwmu_operations_repository.dart';
import '../datasources/pwmu_operations_datasource.dart';
import '../models/pwmu_form_data_model.dart';

class PwmuOperationsRepositoryImpl implements PwmuOperationsRepository {
  final PwmuOperationsDataSource dataSource;

  PwmuOperationsRepositoryImpl({required this.dataSource});

  @override
  Future<Result<List<PwmuOperationEntity>>> getPwmuOperations({int page = 1}) {
    return dataSource.getPwmuOperations(page: page);
  }

  @override
  Future<Result<PwmuDropdownsModel>> getPwmuFormData() {
    return dataSource.getPwmuFormData();
  }

  @override
  Future<Result<PwmuEditDataModel>> getPwmuEditData(int id) {
    return dataSource.getPwmuEditData(id);
  }

  @override
  Future<Result<Map<String, dynamic>>> createPwmuOperation({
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
    return dataSource.createPwmuOperation(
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

  @override
  Future<Result<Map<String, dynamic>>> updatePwmuOperation({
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
    return dataSource.updatePwmuOperation(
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

  @override
  Future<Result<Map<String, dynamic>>> deletePwmuOperation(int id) {
    return dataSource.deletePwmuOperation(id);
  }
}
