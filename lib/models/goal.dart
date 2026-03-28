import 'package:hive_flutter/hive_flutter.dart';

part 'goal.g.dart';

@HiveType(typeId: 4)
class Goal {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final double targetAmount;

  @HiveField(3)
  double currentAmount;

  @HiveField(4)
  final String? description;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final DateTime? targetDate;

  Goal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    this.description,
    required this.createdAt,
    this.targetDate,
  });

  // Calculate progress percentage (0-100)
  double get progressPercentage {
    if (targetAmount <= 0) return 0;
    return (currentAmount / targetAmount * 100).clamp(0, 100);
  }

  // Check if goal is completed
  bool get isCompleted => currentAmount >= targetAmount;

  // Remaining amount to reach target
  double get remainingAmount {
    final remaining = targetAmount - currentAmount;
    return remaining > 0 ? remaining : 0;
  }

  Goal copyWith({
    String? id,
    String? name,
    double? targetAmount,
    double? currentAmount,
    String? description,
    DateTime? createdAt,
    DateTime? targetDate,
  }) {
    return Goal(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      targetDate: targetDate ?? this.targetDate,
    );
  }

  @override
  String toString() =>
      'Goal(id: $id, name: $name, progress: ${progressPercentage.toStringAsFixed(1)}%)';
}
