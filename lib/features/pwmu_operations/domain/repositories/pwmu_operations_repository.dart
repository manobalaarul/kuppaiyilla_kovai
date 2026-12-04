import 'dart:io';

import '../../../../core/network/result.dart';
import '../../data/models/pwmu_form_data_model.dart';
import '../entities/pwmu_operation_entity.dart';

abstract class PwmuOperationsRepository {
  Future<Result<List<PwmuOperationEntity>>> getPwmuOperations({int page = 1});

  Future<Result<PwmuDropdownsModel>> getPwmuFormData();

  Future<Result<PwmuEditDataModel>> getPwmuEditData(int id);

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
  });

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
  });

  Future<Result<Map<String, dynamic>>> deletePwmuOperation(int id);
}
