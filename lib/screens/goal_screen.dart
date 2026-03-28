import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracing_keuangan/controllers/goal_controller.dart';
import 'package:tracing_keuangan/models/index.dart';
import 'package:tracing_keuangan/utils/currency_formatter.dart';

class GoalScreen extends StatelessWidget {
  const GoalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final goalCtrl = Get.find<GoalController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Target & Goal'), centerTitle: true),
      body: Obx(() {
        if (goalCtrl.goals.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.flag, size: 64, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text(
                  'Belum ada target',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => _showAddGoalDialog(context, goalCtrl),
                  icon: const Icon(Icons.add),
                  label: const Text('Buat Target Baru'),
                ),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Overall Progress
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Progress Keseluruhan',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: goalCtrl.totalGoalProgress.value / 100,
                                minHeight: 8,
                                backgroundColor: Colors.grey.shade300,
                                valueColor: AlwaysStoppedAnimation(
                                  goalCtrl.totalGoalProgress.value >= 100
                                      ? Colors.green
                                      : Colors.blue,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${goalCtrl.totalGoalProgress.value.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Target Total: Rp ${CurrencyFormatter.formatCurrency(goalCtrl.totalGoalAmount.value)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Active Goals
              const Text(
                'Target Aktif',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: goalCtrl.getActiveGoals().length,
                itemBuilder: (context, index) {
                  final goal = goalCtrl.getActiveGoals()[index];
                  return _buildGoalCard(context, goal, goalCtrl);
                },
              ),
              const SizedBox(height: 24),

              // Completed Goals
              if (goalCtrl.getCompletedGoals().isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '✓ Target Tercapai',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: goalCtrl.getCompletedGoals().length,
                      itemBuilder: (context, index) {
                        final goal = goalCtrl.getCompletedGoals()[index];
                        return _buildGoalCard(
                          context,
                          goal,
                          goalCtrl,
                          completed: true,
                        );
                      },
                    ),
                  ],
                ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddGoalDialog(context, goalCtrl),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildGoalCard(
    BuildContext context,
    Goal goal,
    GoalController goalCtrl, {
    bool completed = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: Icon(
          completed ? Icons.check_circle : Icons.flag,
          color: completed ? Colors.green : Colors.blue,
        ),
        title: Text(goal.name),
        subtitle: Text(
          'Rp ${CurrencyFormatter.formatCurrency(goal.currentAmount)} / Rp ${CurrencyFormatter.formatCurrency(goal.targetAmount)}',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Progress bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: goal.progressPercentage / 100,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade300,
                    valueColor: AlwaysStoppedAnimation(
                      goal.isCompleted ? Colors.green : Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${goal.progressPercentage.toStringAsFixed(1)}% (${goal.remainingAmount > 0 ? 'Kurang Rp ${CurrencyFormatter.formatCurrency(goal.remainingAmount)}' : 'Tercapai!'})',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                if (goal.description != null && goal.description!.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      const Text(
                        'Deskripsi',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(goal.description!),
                    ],
                  ),
                if (goal.targetDate != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      Text(
                        'Target: ${CurrencyFormatter.formatDate(goal.targetDate!)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () =>
                          _showEditGoalDialog(context, goal, goalCtrl),
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit'),
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        goalCtrl.deleteGoal(goal.id);
                        Get.snackbar('Sukses', 'Target dihapus');
                      },
                      icon: const Icon(Icons.delete),
                      label: const Text('Hapus'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAddGoalDialog(BuildContext context, GoalController goalCtrl) {
    final nameCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    DateTime? targetDate;

    Get.dialog(
      Dialog(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Target Baru',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Target',
                  hintText: 'Cth: Dana Liburan',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Target Jumlah (Rp)',
                  hintText: '5000000',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (Opsional)',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              ListTile(
                title: Text('Tanggal Target (Opsional)'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now().add(const Duration(days: 30)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) {
                    targetDate = picked;
                  }
                },
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Batal'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (nameCtrl.text.isEmpty || targetCtrl.text.isEmpty) {
                        Get.snackbar('Error', 'Nama dan target harus diisi');
                        return;
                      }

                      final target = double.tryParse(targetCtrl.text);
                      if (target == null || target <= 0) {
                        Get.snackbar('Error', 'Target tidak valid');
                        return;
                      }

                      goalCtrl.addGoal(
                        name: nameCtrl.text,
                        targetAmount: target,
                        description: descCtrl.text.isEmpty
                            ? null
                            : descCtrl.text,
                        targetDate: targetDate,
                      );

                      Get.back();
                      Get.snackbar('Sukses', 'Target ditambahkan');
                    },
                    child: const Text('Buat'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditGoalDialog(
    BuildContext context,
    Goal goal,
    GoalController goalCtrl,
  ) {
    final nameCtrl = TextEditingController(text: goal.name);
    final targetCtrl = TextEditingController(
      text: goal.targetAmount.toString(),
    );
    final descCtrl = TextEditingController(text: goal.description);
    DateTime? targetDate = goal.targetDate;

    Get.dialog(
      Dialog(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Edit Target',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Target'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Target Jumlah (Rp)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Deskripsi'),
                maxLines: 2,
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Batal'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final target = double.tryParse(targetCtrl.text);
                      if (target == null || target <= 0) {
                        Get.snackbar('Error', 'Target tidak valid');
                        return;
                      }

                      goalCtrl.updateGoal(
                        goal.copyWith(
                          name: nameCtrl.text,
                          targetAmount: target,
                          description: descCtrl.text,
                          targetDate: targetDate,
                        ),
                      );

                      Get.back();
                      Get.snackbar('Sukses', 'Target diperbarui');
                    },
                    child: const Text('Simpan'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
