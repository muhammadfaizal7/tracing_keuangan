import 'package:hive_flutter/hive_flutter.dart';

part 'account.g.dart';

@HiveType(typeId: 1)
class Account {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  double balance;

  @HiveField(3)
  final DateTime createdAt;

  Account({
    required this.id,
    required this.name,
    required this.balance,
    required this.createdAt,
  });

  Account copyWith({
    String? id,
    String? name,
    double? balance,
    DateTime? createdAt,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'Account(id: $id, name: $name, balance: $balance)';
}
