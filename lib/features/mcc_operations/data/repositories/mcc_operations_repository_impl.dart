import 'dart:io';

import '../../../../core/network/result.dart';
import '../../domain/entities/mcc_operation_entity.dart';
import '../../domain/repositories/mcc_operations_repository.dart';
import '../datasources/mcc_operations_datasource.dart';

class MccOperationsRepositoryImpl implements MccOperationsRepository {
  final MccOperationsDataSource dataSource;

  MccOperationsRepositoryImpl({required this.dataSource});

  @override
  Future<Result<MccOperationsResultData>> getMccOperations({
    int page = 1,
    MccOperationFilter? filter,
  }) {
    return dataSource.getMccOperations(page: page, filter: filter);
  }

  @override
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
  }) {
    return dataSource.createMccOperation(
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

  @override
  Future<Result<Map<String, dynamic>>> confirmReceipt({
    required int operationId,
    required bool isReceived,
    String sourceType = 'compost',
  }) {
    return dataSource.confirmReceipt(
      operationId: operationId,
      isReceived: isReceived,
      sourceType: sourceType,
    );
  }
}

