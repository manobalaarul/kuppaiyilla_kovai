import 'dart:io';

import '../../../../core/network/result.dart';
import '../entities/vermicompost_operation_entity.dart';

abstract class VermicompostOperationsRepository {
  Future<Result<Map<String, dynamic>>> getVermicompostOperations({
    int page = 1,
    VermicompostOperationFilter? filter,
  });

  Future<Result<VermicompostCreateFormData>> getVermicompostCreateFormData({
    required dynamic vermicompostUnitId,
  });

  Future<Result<Map<String, dynamic>>> createVermicompostOperation({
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
  });

  Future<Result<Map<String, dynamic>>> updateVermicompostOperation({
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
  });

  Future<Result<Map<String, dynamic>>> confirmIncomingTransfer({
    required int transferId,
    required bool isConfirmed,
    String sourceType = 'shed',
  });
}
