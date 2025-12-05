// New use case for deleting a transaction
import '../repositories/SSExpense_repository.dart';

class DeleteTransactionUseCase {
  final TransactionRepository repository;

  DeleteTransactionUseCase(this.repository);

  Future<void> execute(String transactionId) async {
    await repository.deleteTransaction(transactionId);
  }
}