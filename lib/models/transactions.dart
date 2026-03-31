import 'package:flutter/widgets.dart';

enum TxType { income, expense }

class Transaction {
  final String id;
  final String title;
  final double amount;
  final TxType type;
  final DateTime date;

  Transaction({
    required this.title,
    required this.amount,
    required this.type,
  })  : id = UniqueKey().toString(),
        date = DateTime.now();
}