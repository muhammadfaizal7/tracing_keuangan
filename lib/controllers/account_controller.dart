import 'package:get/get.dart';
import 'package:tracing_keuangan/models/index.dart';
import 'package:tracing_keuangan/services/hive_service.dart';

class AccountController extends GetxController {
  final accounts = <Account>[].obs;
  final totalBalance = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    loadAccounts();
  }

  void loadAccounts() {
    accounts.value = HiveService.getAllAccounts();
    calculateTotalBalance();
  }

  void calculateTotalBalance() {
    totalBalance.value = HiveService.getTotalBalance();
  }

  Future<void> addAccount(String name) async {
    final newAccount = Account(
      id: 'acc_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      balance: 0,
      createdAt: DateTime.now(),
    );
    await HiveService.addAccount(newAccount);
    loadAccounts();
  }

  Future<void> updateAccountBalance(String accountId, double newBalance) async {
    final account = HiveService.getAccount(accountId);
    if (account != null) {
      await HiveService.updateAccount(account.copyWith(balance: newBalance));
      loadAccounts();
    }
  }

  Future<void> deleteAccount(String accountId) async {
    await HiveService.deleteAccount(accountId);
    loadAccounts();
  }
}
