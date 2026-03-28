import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracing_keuangan/controllers/index.dart';
import 'package:tracing_keuangan/models/index.dart';
import 'package:tracing_keuangan/services/hive_service.dart';
import 'package:tracing_keuangan/utils/currency_formatter.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key});

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  late TextEditingController amountController;
  late TextEditingController noteController;

  String transferType = 'account'; // 'account' or 'goal'
  String? fromAccountId;
  String? toAccountId;
  String? toGoalId;

  List<Account> accounts = [];
  List<Goal> goals = [];

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController();
    noteController = TextEditingController();
    loadData();
  }

  void loadData() {
    accounts = HiveService.getAllAccounts();
    goals = HiveService.getAllGoals();

    if (accounts.isNotEmpty) {
      fromAccountId = accounts.first.id;
      if (accounts.length > 1) {
        toAccountId = accounts[1].id;
      }
    }

    if (goals.isNotEmpty) {
      toGoalId = goals.first.id;
    }

    setState(() {});
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> performTransfer() async {
    if (fromAccountId == null) {
      Get.snackbar('Error', 'Pilih akun sumber');
      return;
    }

    if (amountController.text.isEmpty) {
      Get.snackbar('Error', 'Masukkan jumlah');
      return;
    }

    final amount = double.tryParse(amountController.text);
    if (amount == null || amount <= 0) {
      Get.snackbar('Error', 'Jumlah tidak valid');
      return;
    }

    final fromAccount = HiveService.getAccount(fromAccountId!);
    if (fromAccount == null || fromAccount.balance < amount) {
      Get.snackbar('Error', 'Saldo tidak cukup');
      return;
    }

    try {
      if (transferType == 'account') {
        if (toAccountId == null) {
          Get.snackbar('Error', 'Pilih akun tujuan');
          return;
        }

        await HiveService.transferBetweenAccounts(
          fromAccountId!,
          toAccountId!,
          amount,
          noteController.text.isEmpty ? null : noteController.text,
        );
      } else {
        if (toGoalId == null) {
          Get.snackbar('Error', 'Pilih tujuan goal');
          return;
        }

        await HiveService.transferToGoal(
          fromAccountId!,
          toGoalId!,
          amount,
          noteController.text.isEmpty ? null : noteController.text,
        );
      }

      // Update controllers
      if (Get.isRegistered<AccountController>()) {
        Get.find<AccountController>().loadAccounts();
      }
      if (Get.isRegistered<TransactionController>()) {
        Get.find<TransactionController>().loadTransactions();
      }
      if (Get.isRegistered<GoalController>()) {
        Get.find<GoalController>().loadGoals();
      }

      Get.back();
      Get.snackbar('Sukses', 'Transfer berhasil');
    } catch (e) {
      Get.snackbar('Error', 'Transfer gagal: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transfer Dana'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Transfer Type Selection
            const Text(
              'Tipe Transfer',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        label: Text('Antar Akun'),
                        value: 'account',
                      ),
                      ButtonSegment(label: Text('Ke Goal'), value: 'goal'),
                    ],
                    selected: {transferType},
                    onSelectionChanged: (Set<String> newSelection) {
                      setState(() => transferType = newSelection.first);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // From Account
            const Text(
              'Dari Akun',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: fromAccountId,
              isExpanded: true,
              items: accounts
                  .map(
                    (acc) => DropdownMenuItem(
                      value: acc.id,
                      child: Text(
                        '${acc.name} (Rp ${CurrencyFormatter.formatCurrency(acc.balance)})',
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() => fromAccountId = value);
              },
            ),
            const SizedBox(height: 24),

            // To Account / Goal
            Text(
              transferType == 'account' ? 'Ke Akun' : 'Ke Goal',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            if (transferType == 'account')
              DropdownButton<String>(
                value: toAccountId,
                isExpanded: true,
                items: accounts
                    .where((acc) => acc.id != fromAccountId)
                    .map(
                      (acc) => DropdownMenuItem(
                        value: acc.id,
                        child: Text(acc.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() => toAccountId = value);
                },
              )
            else
              DropdownButton<String>(
                value: toGoalId,
                isExpanded: true,
                items: goals
                    .map(
                      (goal) => DropdownMenuItem(
                        value: goal.id,
                        child: Text(
                          '${goal.name} (${goal.progressPercentage.toStringAsFixed(1)}%)',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() => toGoalId = value);
                },
              ),
            const SizedBox(height: 24),

            // Amount
            const Text(
              'Jumlah',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                hintText: 'Rp 0',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Note
            const Text(
              'Catatan (Opsional)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: noteController,
              decoration: InputDecoration(
                hintText: 'Tambahkan catatan...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // Transfer Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: performTransfer,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Proses Transfer'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
