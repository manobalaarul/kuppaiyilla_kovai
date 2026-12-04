import '../../../../core/network/result.dart';
import '../entities/waste_receipt_entity.dart';
import '../repositories/waste_receipt_repository.dart';

class GetWasteReceiptsUseCase {
  final WasteReceiptRepository repository;
  GetWasteReceiptsUseCase(this.repository);

  Future<Result<List<WasteReceiptEntity>>> call({WasteType? type}) {
    return repository.getReceipts(type: type);
  }
}

class AddWasteReceiptUseCase {
  final WasteReceiptRepository repository;
  AddWasteReceiptUseCase(this.repository);

  Future<Result<WasteReceiptEntity>> call(WasteReceiptEntity receipt) {
    return repository.addReceipt(receipt);
  }
}

class DeleteWasteReceiptUseCase {
  final WasteReceiptRepository repository;
  DeleteWasteReceiptUseCase(this.repository);

  Future<Result<void>> call(String id) {
    return repository.deleteReceipt(id);
  }
}
