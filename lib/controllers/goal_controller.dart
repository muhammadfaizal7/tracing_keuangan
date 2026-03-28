import 'package:get/get.dart';
import 'package:tracing_keuangan/models/index.dart';
import 'package:tracing_keuangan/services/hive_service.dart';

class GoalController extends GetxController {
  final goals = <Goal>[].obs;
  final totalGoalAmount = 0.0.obs;
  final totalGoalProgress = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    loadGoals();
  }

  void loadGoals() {
    goals.value = HiveService.getAllGoals();
    calculateTotals();
  }

  void calculateTotals() {
    totalGoalAmount.value = goals.fold(
      0.0,
      (sum, goal) => sum + goal.targetAmount,
    );

    final totalTarget = goals.fold(0.0, (sum, goal) => sum + goal.targetAmount);
    final totalCurrent = goals.fold(
      0.0,
      (sum, goal) => sum + goal.currentAmount,
    );

    if (totalTarget > 0) {
      totalGoalProgress.value = (totalCurrent / totalTarget * 100).clamp(
        0,
        100,
      );
    } else {
      totalGoalProgress.value = 0;
    }
  }

  Future<void> addGoal({
    required String name,
    required double targetAmount,
    String? description,
    DateTime? targetDate,
  }) async {
    final newGoal = Goal(
      id: 'goal_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      targetAmount: targetAmount,
      currentAmount: 0,
      description: description,
      createdAt: DateTime.now(),
      targetDate: targetDate,
    );
    await HiveService.addGoal(newGoal);
    loadGoals();
  }

  Future<void> updateGoal(Goal goal) async {
    await HiveService.updateGoal(goal);
    loadGoals();
  }

  Future<void> deleteGoal(String goalId) async {
    await HiveService.deleteGoal(goalId);
    loadGoals();
  }

  Future<void> addToGoal(String goalId, double amount) async {
    await HiveService.addToGoal(goalId, amount);
    loadGoals();
  }

  // Get goal by ID
  Goal? getGoalById(String id) {
    try {
      return goals.firstWhere((goal) => goal.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get completed goals
  List<Goal> getCompletedGoals() {
    return goals.where((goal) => goal.isCompleted).toList();
  }

  // Get active (not completed) goals
  List<Goal> getActiveGoals() {
    return goals.where((goal) => !goal.isCompleted).toList();
  }
}
