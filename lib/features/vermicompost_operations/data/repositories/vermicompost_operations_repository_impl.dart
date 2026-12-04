import 'dart:io';

import '../../../../core/network/result.dart';
import '../../domain/entities/vermicompost_operation_entity.dart';
import '../../domain/repositories/vermicompost_operations_repository.dart';
import '../datasources/vermicompost_operations_datasource.dart';

class VermicompostOperationsRepositoryImpl
    implements VermicompostOperationsRepository {
  final VermicompostOperationsDataSource dataSource;

  VermicompostOperationsRepositoryImpl({required this.dataSource});

  @override
  Future<Result<Map<String, dynamic>>> getVermicompostOperations({
    int page = 1,
    VermicompostOperationFilter? filter,
  }) {
    return dataSource.getVermicompostOperations(page: page, filter: filter);
  }

  @override
  Future<Result<VermicompostCreateFormData>> getVermicompostCreateFormData({
    required dynamic vermicompostUnitId,
  }) {
    return dataSource.getVermicompostCreateFormData(
      vermicompostUnitId: vermicompostUnitId,
    );
  }

  @override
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
  }) {
    return dataSource.createVermicompostOperation(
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

  @override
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
  }) {
    return dataSource.updateVermicompostOperation(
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

  @override
  Future<Result<Map<String, dynamic>>> confirmIncomingTransfer({
    required int transferId,
    required bool isConfirmed,
    String sourceType = 'shed',
  }) {
    return dataSource.confirmIncomingTransfer(
      transferId: transferId,
      isConfirmed: isConfirmed,
      sourceType: sourceType,
    );
  }
}
