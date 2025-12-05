import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/constants/SSstrings.dart';
import '../../domain/repositories/SSExpense_repository.dart';
import '../models/SSExpense_model.dart';

class FirebaseTransactionRepository implements TransactionRepository {
  final CollectionReference _expensesCollection =
  FirebaseFirestore.instance.collection('Expenses');

  @override
  Future<void> addTransaction(ExpenseTransaction transaction) async {
    try {
      await _expensesCollection.add(transaction.toMap());
    } catch (e) {
      throw Exception('${AppMessages.errorAddingTransaction}$e');
    }
  }

  @override
  Future<List<ExpenseTransaction>> getTransactions() async {
    try {
      final querySnapshot = await _expensesCollection
          .orderBy('transDate', descending: true)
          .get();
      return querySnapshot.docs
          .map((doc) => ExpenseTransaction.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('${AppMessages.errorLoadingTotals}$e');
    }
  }

  @override
  Future<void> updateTransaction(String id, ExpenseTransaction transaction) async {
    try {
      await _expensesCollection.doc(id).update(transaction.toMap());
    } catch (e) {
      throw Exception('Error updating transaction: $e');
    }
  }


  @override
  Future<void> deleteTransaction(String transactionId) async {
    try {
      await _expensesCollection.doc(transactionId).delete();
    } catch (e) {
      throw Exception('Error deleting transaction: $e');
    }
  }
  //
}


