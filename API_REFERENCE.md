# 📚 API Reference - Phase 1

## 🗄️ HiveService

### Initialization

```dart
static Future<void> initHive()
```

- Initialize Hive flutter
- Register Hive adapters
- Open boxes untuk 3 entities
- Load default data (accounts & categories)

### Account Operations

```dart
static List<Account> getAllAccounts()
// Returns all accounts

static Account? getAccount(String id)
// Get single account by ID

static Future<void> addAccount(Account account)
// Save new account to Hive

static Future<void> updateAccount(Account account)
// Update existing account (replaces by id)

static Future<void> deleteAccount(String id)
// Delete account from Hive
```

### Category Operations

```dart
static List<Category> getAllCategories()
// Returns all categories

static List<Category> getCategoriesByType(String type)
// Get categories filtered by 'income' or 'expense'

static Category? getCategory(String id)
// Get single category by ID
```

### Transaction Operations

```dart
static List<Transaction> getAllTransactions()
// Returns all transactions

static List<Transaction> getTransactionsByAccount(String accountId)
// Get transactions for specific account

static Future<void> addTransaction(Transaction transaction)
// Save new transaction to Hive
```

### Calculations

```dart
static double getTotalIncome()
// Sum of all 'income' type transactions

static double getTotalExpense()
// Sum of all 'expense' type transactions

static double getTotalBalance()
// Sum of all account balances
```

### Utilities

```dart
static Future<void> clearAll()
// Clear all boxes (for reset/testing)
```

---

## 🎮 AccountController (extends GetxController)

### Observable Properties

```dart
final accounts = <Account>[].obs;      // List of accounts
final totalBalance = 0.0.obs;           // Total balance across all accounts
```

### Methods

```dart
void loadAccounts()
// Fetch all accounts from Hive and update total balance

Future<void> addAccount(String name)
// Create new account with name and 0 balance

Future<void> updateAccountBalance(String accountId, double newBalance)
// Update specific account balance

Future<void> deleteAccount(String accountId)
// Delete account and reload

void calculateTotalBalance()
// Recalculate total balance from all accounts
```

### Usage Example

```dart
final ctrl = Get.find<AccountController>();

// Watch changes
ever(ctrl.accounts, (_) {
  print('Accounts changed!');
});

// Add account
await ctrl.addAccount('Bank BCA');

// Update balance
await ctrl.updateAccountBalance('acc_id', 500000);

// Get current total
double total = ctrl.totalBalance.value;
```

---

## 🧮 TransactionController (extends GetxController)

### Observable Properties

```dart
final transactions = <Transaction>[].obs;    // All transactions
final totalIncome = 0.0.obs;                 // Total income
final totalExpense = 0.0.obs;                // Total expense
```

### Methods

```dart
void loadTransactions()
// Load all transactions and calculate totals

void calculateTotals()
// Recalculate income and expense totals

Future<void> addTransaction({
  required String type,              // 'income' or 'expense'
  required double amount,            // Amount (positive)
  required String categoryId,        // Category ID
  required String accountId,         // Account ID
  required DateTime date,            // Transaction date
  String? note,                      // Optional note
})
// Create transaction, update account balance, and notify

List<Transaction> getRecentTransactions({int limit = 5})
// Get last N transactions sorted by date (newest first)
```

### Usage Example

```dart
final ctrl = Get.find<TransactionController>();

// Add income
await ctrl.addTransaction(
  type: 'income',
  amount: 1000000,
  categoryId: 'cat_income',
  accountId: 'acc_cash',
  date: DateTime.now(),
  note: 'Salary',
);

// Get recent transactions
List<Transaction> recent = ctrl.getRecentTransactions(limit: 10);

// Watch totals
ever(ctrl.totalIncome, (income) {
  print('Income updated: $income');
});
```

---

## 🎨 DashboardScreen

### Properties (StatelessWidget)

```dart
// Uses GetX to find controllers
Get.find<AccountController>()
Get.find<TransactionController>()
```

### Widget Tree

```
Scaffold
├── AppBar
│   └── Title: "Dashboard Keuangan"
├── SingleChildScrollView
│   └── Column
│       ├── Total Balance Card (Gradient)
│       ├── SizedBox (20px)
│       ├── Row: Income & Expense Cards
│       ├── SizedBox (24px)
│       ├── "Recent Transactions" + "Lihat Semua"
│       └── ListView: Recent Transactions
└── FloatingActionButton (+)
    └── Navigate to AddTransactionScreen
```

### Reactive Elements (Obx)

- Total balance updates when account changes
- Income total updates on new transaction
- Expense total updates on new transaction
- Recent transaction list updates in real-time

---

## 📝 AddTransactionScreen

### State Properties

```dart
late TextEditingController amountController;
late TextEditingController noteController;

String selectedType = 'expense';
String? selectedAccountId;
String? selectedCategoryId;
DateTime selectedDate = DateTime.now();

List<Account> accounts = [];
List<Category> categories = [];
```

### Key Methods

```dart
void loadData()
// Load accounts and set categories based on type

void updateCategories()
// Refresh categories when type changes (income/expense)

void saveTransaction()
// Validate input and call TransactionController.addTransaction()
```

### Validation

- Account ID required
- Category ID required
- Amount required and must be > 0
- Amount must be valid double

### Navigation

```dart
Get.to(() => const AddTransactionScreen())  // Go to form
Get.back()                                   // Return to dashboard
```

---

## 📊 Data Models

### Account

```dart
class Account {
  final String id;           // Unique identifier
  final String name;         // Display name
  double balance;            // Current balance
  final DateTime createdAt;  // Creation timestamp
}
```

### Category

```dart
class Category {
  final String id;           // Unique identifier
  final String name;         // Display name
  final String type;         // 'income' or 'expense'
  final String? icon;        // Icon name (optional)
  final DateTime createdAt;  // Creation timestamp
}
```

### Transaction

```dart
class Transaction {
  final String id;           // Unique identifier
  final String type;         // 'income' or 'expense' or 'transfer'
  final double amount;       // Amount in Rp
  final DateTime date;       // Transaction date
  final String categoryId;   // Reference to Category
  final String accountId;    // Reference to Account (from)
  final String? toAccountId; // Reference to Account (to) - for transfers
  final String? note;        // Optional description
  final DateTime createdAt;  // Creation timestamp
}
```

---

## 🔧 Utility Functions

### Currency Formatting

```dart
import 'package:intl/intl.dart';

final formatted = NumberFormat('#,###', 'id_ID').format(1000000);
// Output: "1.000.000"
```

### Date Formatting

```dart
DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(DateTime.now());
// Output: "28 Mar 2026, 14:30"
```

### Color by Transaction Type

```dart
Color color = txn.type == 'income' ? Colors.green : Colors.red;
```

### Generate Unique ID

```dart
final id = 'txn_${DateTime.now().millisecondsSinceEpoch}';
```

---

## 🚨 Error Handling

### GetX Snackbar

```dart
Get.snackbar(
  'Error',              // Title
  'Message here',       // Message
  duration: Duration(seconds: 2),
  snackPosition: SnackPosition.BOTTOM,
);
```

### Try-Catch Pattern

```dart
try {
  await HiveService.addTransaction(txn);
  Get.snackbar('Sukses', 'Transaksi berhasil ditambahkan');
} catch (e) {
  Get.snackbar('Error', 'Gagal menambahkan transaksi: $e');
}
```

---

## 📦 Default Data

### Initial Accounts

```dart
Account(
  id: 'acc_cash',
  name: 'Uang Tunai',
  balance: 0,
  createdAt: DateTime.now(),
)
```

### Initial Categories

| ID                | Name       | Type    |
| ----------------- | ---------- | ------- |
| cat_income        | Pendapatan | income  |
| cat_food          | Makan      | expense |
| cat_transport     | Transport  | expense |
| cat_entertainment | Hiburan    | expense |

---

## 🔄 Typical Flow

### Add Income Transaction

```
User Input (Form)
    ↓
AddTransactionScreen.saveTransaction()
    ↓
Validate input
    ↓
TransactionController.addTransaction()
    ↓
Get Account from HiveService
    ↓
Update Account balance (balance += amount)
    ↓
Save updated Account to Hive
    ↓
Save Transaction to Hive
    ↓
TransactionController.loadTransactions() (trigger update)
    ↓
Dashboard automatically updates (via Obx)
```

---

## 📋 Integration Checklist

- [x] Models have Hive adapters
- [x] HiveService handles all DB ops
- [x] Controllers use GetX properly
- [x] Screens use Obx for reactivity
- [x] Navigation with Get.to/Get.back
- [x] Error handling with snackbar
- [x] Date formatting with locale
- [x] Currency formatting with intl

---

**Last Updated:** March 28, 2026
