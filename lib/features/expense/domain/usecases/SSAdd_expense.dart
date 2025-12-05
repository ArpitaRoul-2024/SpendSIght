import '../../data/models/SSExpense_model.dart';
import '../repositories/SSExpense_repository.dart';

class AddTransactionUseCase {
  final TransactionRepository repository;

  AddTransactionUseCase(this.repository);

  Future<void> execute(ExpenseTransaction transaction) async {
    await repository.addTransaction(transaction);
  }
}

class FetchTransactionsUseCase {
  final TransactionRepository repository;

  FetchTransactionsUseCase(this.repository);

  Future<List<ExpenseTransaction>> execute() async {
    return await repository.getTransactions();
  }
}

class UpdateTransactionUseCase {
  final TransactionRepository repository;

  UpdateTransactionUseCase(this.repository);

  Future<void> execute(String id, ExpenseTransaction transaction) async {
    await repository.updateTransaction(id, transaction);
  }
}