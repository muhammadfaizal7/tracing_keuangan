import 'package:hive_flutter/hive_flutter.dart';

part 'category.g.dart';

@HiveType(typeId: 2)
class Category {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String type; // 'income' or 'expense'

  @HiveField(3)
  final String? icon;

  @HiveField(4)
  final DateTime createdAt;

  Category({
    required this.id,
    required this.name,
    required this.type,
    this.icon,
    required this.createdAt,
  });

  Category copyWith({
    String? id,
    String? name,
    String? type,
    String? icon,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      icon: icon ?? this.icon,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() => 'Category(id: $id, name: $name, type: $type)';
}
