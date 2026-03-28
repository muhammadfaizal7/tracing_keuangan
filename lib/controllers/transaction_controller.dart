import 'package:get/get.dart';
import 'package:tracing_keuangan/models/index.dart';
import 'package:tracing_keuangan/services/hive_service.dart';
import 'account_controller.dart';

class TransactionController extends GetxController {
  final transactions = <Transaction>[].obs;
  final totalIncome = 0.0.obs;
  final totalExpense = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    loadTransactions();
  }

  void loadTransactions() {
    transactions.value = HiveService.getAllTransactions();
    calculateTotals();
  }

  void calculateTotals() {
    totalIncome.value = HiveService.getTotalIncome();
    totalExpense.value = HiveService.getTotalExpense();
  }

  Future<void> addTransaction({
    required String type,
    required double amount,
    required String categoryId,
    required String accountId,
    required DateTime date,
    String? note,
  }) async {
    final newTransaction = Transaction(
      id: 'txn_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      amount: amount,
      date: date,
      categoryId: categoryId,
      accountId: accountId,
      note: note,
      createdAt: DateTime.now(),
    );

    // Update account balance
    final account = HiveService.getAccount(accountId);
    if (account != null) {
      double newBalance = account.balance;
      if (type == 'income') {
        newBalance += amount;
      } else if (type == 'expense') {
        newBalance -= amount;
      }
      await HiveService.updateAccount(account.copyWith(balance: newBalance));
    }

    // Save transaction
    await HiveService.addTransaction(newTransaction);
    loadTransactions();

    // Update account controller if exists
    if (Get.isRegistered<AccountController>()) {
      Get.find<AccountController>().loadAccounts();
    }
  }

  List<Transaction> getRecentTransactions({int limit = 5}) {
    final sorted = List<Transaction>.from(transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(limit).toList();
  }
}
