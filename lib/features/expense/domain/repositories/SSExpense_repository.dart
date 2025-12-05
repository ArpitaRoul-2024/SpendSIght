import '../../data/models/SSExpense_model.dart';

abstract class TransactionRepository {
  Future<void> addTransaction(ExpenseTransaction transaction);
  Future<List<ExpenseTransaction>> getTransactions();
  Future<void> updateTransaction(String id, ExpenseTransaction transaction); // Added
  Future<void> deleteTransaction(String transactionId);
}