import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../domain/entities/waste_receipt_entity.dart';
import '../../domain/repositories/waste_receipt_repository.dart';
import '../datasources/waste_receipt_datasource.dart';
import '../models/waste_receipt_model.dart';

class WasteReceiptRepositoryImpl implements WasteReceiptRepository {
  final WasteReceiptDataSource dataSource;

  WasteReceiptRepositoryImpl({required this.dataSource});

  @override
  Future<Result<List<WasteReceiptEntity>>> getReceipts({
    WasteType? type,
  }) async {
    try {
      final list = await dataSource.getReceipts(type: type);
      return Success(list);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<WasteReceiptEntity>> addReceipt(
    WasteReceiptEntity receipt,
  ) async {
    try {
      final model = WasteReceiptModel.fromEntity(receipt);
      final added = await dataSource.addReceipt(model);
      return Success(added);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteReceipt(String id) async {
    try {
      await dataSource.deleteReceipt(id);
      return const Success(null);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }
}
