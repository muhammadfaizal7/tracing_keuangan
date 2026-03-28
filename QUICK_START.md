# 🚀 Quick Start Guide - Tracing Keuangan

## ⚡ Jalankan App

```bash
cd "d:\VScode\belajar flutter\tracing_keuangan"
flutter run
```

## 📝 Tambah Fitur Baru

### Contoh 1: Tambah Account via API

```dart
// Di AccountController
Future<void> addAccountFromAPI(String name, double balance) async {
  final newAccount = Account(
    id: 'acc_${DateTime.now().millisecondsSinceEpoch}',
    name: name,
    balance: balance,
    createdAt: DateTime.now(),
  );
  await HiveService.addAccount(newAccount);
  loadAccounts();
}
```

### Contoh 2: Filter Transactions by Date

```dart
// Di TransactionController
List<Transaction> getTransactionsByDate(DateTime date) {
  return transactions.where((txn) {
    return txn.date.year == date.year &&
           txn.date.month == date.month &&
           txn.date.day == date.day;
  }).toList();
}
```

### Contoh 3: Export ke CSV

```dart
// Di HiveService
static String exportToCSV() {
  final txns = getAllTransactions();
  StringBuffer csv = StringBuffer('id,type,amount,date,category\n');

  for (var txn in txns) {
    csv.writeln(
      '${txn.id},${txn.type},${txn.amount},${txn.date},${txn.categoryId}'
    );
  }
  return csv.toString();
}
```

## 🛠️ Common Tasks

### Hapus semua data

```dart
await HiveService.clearAll();
Get.find<AccountController>().loadAccounts();
Get.find<TransactionController>().loadTransactions();
```

### Format Currency

```dart
// Sudah ada di Hive
import 'package:intl/intl.dart';

final formatted = NumberFormat('#,###', 'id_ID').format(amount);
// Output: 1,000,000
```

### Format Date

```dart
DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dateTime);
// Output: 28 Mar 2026, 14:30
```

## 🔍 Debugging

### Check Hive Box Contents

```dart
// Di debug console
final box = Hive.box<Transaction>('transactions');
print('Total transactions: ${box.length}');
box.values.forEach((txn) => print('$txn'));
```

### Check GetX State

```dart
// Di any screen
final ctrl = Get.find<TransactionController>();
print('Income: ${ctrl.totalIncome.value}');
print('Expense: ${ctrl.totalExpense.value}');
```

### Check App Logs

```bash
flutter logs
```

## 📦 Generate Files After Model Changes

```bash
dart run build_runner build
```

## ✨ Code Style

### Naming Convention

- Classes: `PascalCase` → `DashboardScreen`
- Variables: `camelCase` → `totalBalance`
- Constants: `UPPER_CASE` → `MAX_AMOUNT`
- Private: `_leadingUnderscore` → `_initData()`

### File Structure

```
lib/
├── models/           ← Data classes
├── services/         ← Business logic
├── controllers/      ← State management
├── screens/          ← UI widgets
└── main.dart        ← Entry point
```

## 📚 Documentation Comments

```dart
/// Tambah transaksi ke database dan update account balance
///
/// [type] Tipe transaksi: 'income' atau 'expense'
/// [amount] Jumlah uang (positif)
/// [categoryId] ID kategori dari database
///
/// Throws [Exception] jika account tidak ditemukan
Future<void> addTransaction({
  required String type,
  required double amount,
  required String categoryId,
}) async {
  // Implementation
}
```

## 🎯 Tips Performance

1. **Hive Queries** - Jangan query di loop

   ```dart
   // ❌ SALAH
   for (var id in accountIds) {
     HiveService.getAccount(id); // Query repeated
   }

   // ✅ BENAR
   List<Account> accounts = HiveService.getAllAccounts();
   ```

2. **GetX Updates** - Use .obs properly

   ```dart
   // Reactive
   RxList<Transaction> transactions = <Transaction>[].obs;

   // Update daftar
   transactions.value = newList; // Trigger rebuild
   ```

3. **DateTime** - Gunakan DateTime.now() konsisten
   ```dart
   final createdAt = DateTime.now();
   // Jangan: DateTime.now().toLocal() (inconsistent)
   ```

## 🐛 Common Errors

| Error                                            | Solusi                               |
| ------------------------------------------------ | ------------------------------------ |
| `Target of URI hasn't been generated`            | Run `dart run build_runner build`    |
| `Null check operator used on null`               | Check variable initialization        |
| `Type '_InternalLinkedHashMap' is not a subtype` | Hive adapter mismatch - rebuild      |
| `No Material widget found`                       | Wrap dengan `GetMaterialApp` di main |

## 📞 Testing Transaction

```dart
// Quick test di console
final ctrl = Get.find<TransactionController>();

// Tambah income 100k
await ctrl.addTransaction(
  type: 'income',
  amount: 100000,
  categoryId: 'cat_income',
  accountId: 'acc_cash',
  date: DateTime.now(),
);

print('Total Income: ${ctrl.totalIncome.value}');
```

---

**Happy Coding! 🎉**
