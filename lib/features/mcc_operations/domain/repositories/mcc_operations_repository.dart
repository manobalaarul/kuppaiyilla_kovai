import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/mcc_operation_entity.dart';

abstract class MccOperationsRepository {
  Future<Result<MccOperationsResultData>> getMccOperations({
    int page = 1,
    MccOperationFilter? filter,
  });

  Future<Result<Map<String, dynamic>>> createMccOperation({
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
  });

  Future<Result<Map<String, dynamic>>> confirmReceipt({
    required int operationId,
    required bool isReceived,
    String sourceType = 'compost',
  });
}

