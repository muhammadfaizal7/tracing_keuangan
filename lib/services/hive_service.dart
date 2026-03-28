import 'package:hive_flutter/hive_flutter.dart';
import 'package:tracing_keuangan/models/index.dart';

class HiveService {
  static const String accountsBox = 'accounts';
  static const String categoriesBox = 'categories';
  static const String transactionsBox = 'transactions';
  static const String goalsBox = 'goals';

  // Initialize Hive and register adapters
  static Future<void> initHive() async {
    await Hive.initFlutter();

    // Register adapters only if not already registered
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(AccountAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(CategoryAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(TransactionAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(GoalAdapter());
    }

    // Open boxes
    await Hive.openBox<Account>(accountsBox);
    await Hive.openBox<Category>(categoriesBox);
    await Hive.openBox<Transaction>(transactionsBox);
    await Hive.openBox<Goal>(goalsBox);

    // Initialize default data if empty
    await _initializeDefaultData();
  }

  // Initialize default categories dan account
  static Future<void> _initializeDefaultData() async {
    final catBox = Hive.box<Category>(categoriesBox);
    final accBox = Hive.box<Account>(accountsBox);

    // Add default categories if empty
    if (catBox.isEmpty) {
      final defaultCategories = [
        // Income categories
        Category(
          id: 'cat_income',
          name: 'Pendapatan',
          type: 'income',
          icon: '💰',
          createdAt: DateTime.now(),
        ),
        Category(
          id: 'cat_bonus',
          name: 'Bonus',
          type: 'income',
          icon: '🎁',
          createdAt: DateTime.now(),
        ),
        Category(
          id: 'cat_invest_return',
          name: 'Return Investasi',
          type: 'income',
          icon: '📈',
          createdAt: DateTime.now(),
        ),
        // Expense categories
        Category(
          id: 'cat_food',
          name: 'Makan & Minuman',
          type: 'expense',
          icon: '🍽️',
          createdAt: DateTime.now(),
        ),
        Category(
          id: 'cat_transport',
          name: 'Transport',
          type: 'expense',
          icon: '🚗',
          createdAt: DateTime.now(),
        ),
        Category(
          id: 'cat_entertainment',
          name: 'Hiburan',
          type: 'expense',
          icon: '🎬',
          createdAt: DateTime.now(),
        ),
        Category(
          id: 'cat_shopping',
          name: 'Belanja',
          type: 'expense',
          icon: '🛍️',
          createdAt: DateTime.now(),
        ),
        Category(
          id: 'cat_utility',
          name: 'Listrik & Air',
          type: 'expense',
          icon: '⚡',
          createdAt: DateTime.now(),
        ),
        Category(
          id: 'cat_health',
          name: 'Kesehatan',
          type: 'expense',
          icon: '🏥',
          createdAt: DateTime.now(),
        ),
        Category(
          id: 'cat_subscription',
          name: 'Langganan',
          type: 'expense',
          icon: '📺',
          createdAt: DateTime.now(),
        ),
      ];

      for (var category in defaultCategories) {
        await catBox.put(category.id, category);
      }
    }

    // Add default accounts if empty
    if (accBox.isEmpty) {
      final defaultAccounts = [
        Account(
          id: 'acc_bank_bca',
          name: 'Bank BCA',
          balance: 5000000,
          createdAt: DateTime.now(),
        ),
        Account(
          id: 'acc_bank_mandiri',
          name: 'Bank Mandiri',
          balance: 3000000,
          createdAt: DateTime.now(),
        ),
        Account(
          id: 'acc_bank_bri',
          name: 'Bank BRI',
          balance: 2500000,
          createdAt: DateTime.now(),
        ),
        Account(
          id: 'acc_ewallet_gopay',
          name: 'GoPay',
          balance: 750000,
          createdAt: DateTime.now(),
        ),
        Account(
          id: 'acc_ewallet_ovo',
          name: 'OVO',
          balance: 500000,
          createdAt: DateTime.now(),
        ),
        Account(
          id: 'acc_ewallet_dana',
          name: 'DANA',
          balance: 300000,
          createdAt: DateTime.now(),
        ),
        Account(
          id: 'acc_cash',
          name: 'Uang Tunai',
          balance: 1500000,
          createdAt: DateTime.now(),
        ),
      ];

      for (var account in defaultAccounts) {
        await accBox.put(account.id, account);
      }
    }
  }

  // Get all accounts
  static List<Account> getAllAccounts() {
    final box = Hive.box<Account>(accountsBox);
    return box.values.toList();
  }

  // Get account by ID
  static Account? getAccount(String id) {
    final box = Hive.box<Account>(accountsBox);
    return box.get(id);
  }

  // Add account
  static Future<void> addAccount(Account account) async {
    final box = Hive.box<Account>(accountsBox);
    await box.put(account.id, account);
  }

  // Update account
  static Future<void> updateAccount(Account account) async {
    final box = Hive.box<Account>(accountsBox);
    await box.put(account.id, account);
  }

  // Delete account
  static Future<void> deleteAccount(String id) async {
    final box = Hive.box<Account>(accountsBox);
    await box.delete(id);
  }

  // Get all categories
  static List<Category> getAllCategories() {
    final box = Hive.box<Category>(categoriesBox);
    return box.values.toList();
  }

  // Get categories by type
  static List<Category> getCategoriesByType(String type) {
    final box = Hive.box<Category>(categoriesBox);
    return box.values.where((cat) => cat.type == type).toList();
  }

  // Get category by ID
  static Category? getCategory(String id) {
    final box = Hive.box<Category>(categoriesBox);
    return box.get(id);
  }

  // Get all transactions
  static List<Transaction> getAllTransactions() {
    final box = Hive.box<Transaction>(transactionsBox);
    return box.values.toList();
  }

  // Get transactions by account
  static List<Transaction> getTransactionsByAccount(String accountId) {
    final box = Hive.box<Transaction>(transactionsBox);
    return box.values.where((txn) => txn.accountId == accountId).toList();
  }

  // Add transaction
  static Future<void> addTransaction(Transaction transaction) async {
    final box = Hive.box<Transaction>(transactionsBox);
    await box.put(transaction.id, transaction);
  }

  // Get total income
  static double getTotalIncome() {
    final box = Hive.box<Transaction>(transactionsBox);
    return box.values
        .where((txn) => txn.type == 'income')
        .fold(0.0, (sum, txn) => sum + txn.amount);
  }

  // Get total expense
  static double getTotalExpense() {
    final box = Hive.box<Transaction>(transactionsBox);
    return box.values
        .where((txn) => txn.type == 'expense')
        .fold(0.0, (sum, txn) => sum + txn.amount);
  }

  // Get total account balance
  static double getTotalBalance() {
    final box = Hive.box<Account>(accountsBox);
    return box.values.fold(0.0, (sum, acc) => sum + acc.balance);
  }

  // Clear all boxes (untuk reset)
  static Future<void> clearAll() async {
    await Hive.box<Account>(accountsBox).clear();
    await Hive.box<Category>(categoriesBox).clear();
    await Hive.box<Transaction>(transactionsBox).clear();
    await Hive.box<Goal>(goalsBox).clear();
  }

  // ============ GOAL OPERATIONS ============

  // Get all goals
  static List<Goal> getAllGoals() {
    final box = Hive.box<Goal>(goalsBox);
    return box.values.toList();
  }

  // Get goal by ID
  static Goal? getGoal(String id) {
    final box = Hive.box<Goal>(goalsBox);
    return box.get(id);
  }

  // Add goal
  static Future<void> addGoal(Goal goal) async {
    final box = Hive.box<Goal>(goalsBox);
    await box.put(goal.id, goal);
  }

  // Update goal
  static Future<void> updateGoal(Goal goal) async {
    final box = Hive.box<Goal>(goalsBox);
    await box.put(goal.id, goal);
  }

  // Delete goal
  static Future<void> deleteGoal(String id) async {
    final box = Hive.box<Goal>(goalsBox);
    await box.delete(id);
  }

  // Add to goal (increase current amount)
  static Future<void> addToGoal(String goalId, double amount) async {
    final goal = getGoal(goalId);
    if (goal != null) {
      final updated = goal.copyWith(currentAmount: goal.currentAmount + amount);
      await updateGoal(updated);
    }
  }

  // ============ TRANSFER LOGIC ============

  // Transfer between accounts
  static Future<void> transferBetweenAccounts(
    String fromAccountId,
    String toAccountId,
    double amount,
    String? note,
  ) async {
    final fromAccount = getAccount(fromAccountId);
    final toAccount = getAccount(toAccountId);

    if (fromAccount == null || toAccount == null) return;

    // Deduct from source
    await updateAccount(
      fromAccount.copyWith(balance: fromAccount.balance - amount),
    );

    // Add to destination
    await updateAccount(
      toAccount.copyWith(balance: toAccount.balance + amount),
    );

    // Create transfer transactions
    final txn = Transaction(
      id: 'txn_${DateTime.now().millisecondsSinceEpoch}',
      type: 'transfer',
      amount: amount,
      date: DateTime.now(),
      categoryId: 'cat_transfer',
      accountId: fromAccountId,
      toAccountId: toAccountId,
      note: note,
      createdAt: DateTime.now(),
    );

    await addTransaction(txn);
  }

  // Transfer to goal
  static Future<void> transferToGoal(
    String fromAccountId,
    String goalId,
    double amount,
    String? note,
  ) async {
    final account = getAccount(fromAccountId);
    final goal = getGoal(goalId);

    if (account == null || goal == null) return;

    // Deduct from account
    await updateAccount(account.copyWith(balance: account.balance - amount));

    // Add to goal
    await addToGoal(goalId, amount);

    // Create transaction
    final txn = Transaction(
      id: 'txn_${DateTime.now().millisecondsSinceEpoch}',
      type: 'transfer',
      amount: amount,
      date: DateTime.now(),
      categoryId: 'cat_transfer',
      accountId: fromAccountId,
      note: note ?? 'Transfer to goal: ${goal.name}',
      createdAt: DateTime.now(),
    );

    await addTransaction(txn);
  }
}
