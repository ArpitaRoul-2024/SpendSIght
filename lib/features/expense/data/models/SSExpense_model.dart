import 'package:cloud_firestore/cloud_firestore.dart';

class ExpenseTransaction {
  final String id;
  final String transAmt;
  final String transCategory;
  final DateTime transDate;
  final String transMode;
  final String transType;

  ExpenseTransaction({
    required this.id,
    required this.transAmt,
    required this.transCategory,
    required this.transDate,
    required this.transMode,
    required this.transType,
  });

  Map<String, dynamic> toMap() {
    return {
      'transAmt': transAmt,
      'transCategory': transCategory,
      'transDate': Timestamp.fromDate(transDate),
      'transMode': transMode,
      'transType': transType,
    };
  }

  factory ExpenseTransaction.fromMap(String id, Map<String, dynamic> map) {
    return ExpenseTransaction(
      id: id,
      transAmt: map['transAmt']?.toString() ?? '0',
      transCategory: map['transCategory'] ?? '',
      transDate: (map['transDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      transMode: map['transMode'] ?? '',
      transType: map['transType'] ?? '',
    );
  }
}