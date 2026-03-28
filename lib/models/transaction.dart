import 'package:hive_flutter/hive_flutter.dart';

part 'transaction.g.dart';

@HiveType(typeId: 3)
class Transaction {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String type; // 'income', 'expense', 'transfer'

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final String categoryId;

  @HiveField(5)
  final String accountId;

  @HiveField(6)
  final String? toAccountId; // untuk transfer

  @HiveField(7)
  final String? note;

  @HiveField(8)
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.categoryId,
    required this.accountId,
    this.toAccountId,
    this.note,
    required this.createdAt,
  });

  Transaction copyWith({
    String? id,
    String? type,
    double? amount,
    DateTime? date,
    String? categoryId,
    String? accountId,
    String? toAccountId,
    String? note,
    DateTime? createdAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      categoryId: categoryId ?? this.categoryId,
      accountId: accountId ?? this.accountId,
      toAccountId: toAccountId ?? this.toAccountId,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() =>
      'Transaction(id: $id, type: $type, amount: $amount, date: $date)';
}
