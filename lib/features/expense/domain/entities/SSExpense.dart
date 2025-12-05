
import '../../data/models/SSExpense_model.dart';

class TransactionState {
  final List<ExpenseTransaction> transactions;
  final bool isLoading;
  final DateTime selectedDate;
  final String currentDate;
  final int selectedTypeIndex;
  final String appBarTitle;
  final bool isSelectionMode;
  final List<String> selectedTransactionIds;
  final String? error;
  final Map<String, double> totals;

  TransactionState({
    required this.transactions,
    required this.isLoading,
    required this.selectedDate,
    required this.currentDate,
    required this.selectedTypeIndex,
    required this.appBarTitle,
    this.isSelectionMode = false,
    this.selectedTransactionIds = const [],
    this.error,
    Map<String, double>? totals,
  }) : this.totals = totals ?? {'income': 0.0, 'expenses': 0.0, 'total': 0.0};

  TransactionState copyWith({
    List<ExpenseTransaction>? transactions,
    bool? isLoading,
    DateTime? selectedDate,
    String? currentDate,
    int? selectedTypeIndex,
    String? appBarTitle,
    bool? isSelectionMode,
    List<String>? selectedTransactionIds,
    String? error,
    Map<String, double>? totals,
  }) {
    return TransactionState(
      transactions: transactions ?? this.transactions,
      isLoading: isLoading ?? this.isLoading,
      selectedDate: selectedDate ?? this.selectedDate,
      currentDate: currentDate ?? this.currentDate,
      selectedTypeIndex: selectedTypeIndex ?? this.selectedTypeIndex,
      appBarTitle: appBarTitle ?? this.appBarTitle,
      isSelectionMode: isSelectionMode ?? this.isSelectionMode,
      selectedTransactionIds: selectedTransactionIds ?? this.selectedTransactionIds,
      error: error,
      totals: totals ?? this.totals,
    );
  }
}