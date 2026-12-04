import '../../../../core/network/result.dart';
import '../entities/waste_receipt_entity.dart';

abstract class WasteReceiptRepository {
  Future<Result<List<WasteReceiptEntity>>> getReceipts({WasteType? type});
  Future<Result<WasteReceiptEntity>> addReceipt(WasteReceiptEntity receipt);
  Future<Result<void>> deleteReceipt(String id);
}
