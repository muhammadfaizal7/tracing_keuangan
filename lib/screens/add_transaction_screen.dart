import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracing_keuangan/controllers/transaction_controller.dart';
import 'package:tracing_keuangan/models/index.dart';
import 'package:tracing_keuangan/services/hive_service.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late TextEditingController amountController;
  late TextEditingController noteController;
  String selectedType = 'expense';
  String? selectedAccountId;
  String? selectedCategoryId;
  DateTime selectedDate = DateTime.now();

  List<Account> accounts = [];
  List<Category> categories = [];

  @override
  void initState() {
    super.initState();
    amountController = TextEditingController();
    noteController = TextEditingController();
    loadData();
  }

  void loadData() {
    accounts = HiveService.getAllAccounts();
    if (accounts.isNotEmpty) {
      selectedAccountId = accounts.first.id;
    }
    updateCategories();
    setState(() {});
  }

  void updateCategories() {
    categories = HiveService.getCategoriesByType(selectedType);
    if (categories.isNotEmpty) {
      selectedCategoryId = categories.first.id;
    }
    setState(() {});
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  void saveTransaction() {
    if (selectedAccountId == null || selectedCategoryId == null) {
      Get.snackbar('Error', 'Pilih akun dan kategori');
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

    Get.find<TransactionController>().addTransaction(
      type: selectedType,
      amount: amount,
      categoryId: selectedCategoryId!,
      accountId: selectedAccountId!,
      date: selectedDate,
      note: noteController.text.isEmpty ? null : noteController.text,
    );

    Get.back();
    Get.snackbar('Sukses', 'Transaksi berhasil ditambahkan');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type Selection
            const Text(
              'Tipe Transaksi',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(label: Text('Income'), value: 'income'),
                      ButtonSegment(label: Text('Expense'), value: 'expense'),
                    ],
                    selected: {selectedType},
                    onSelectionChanged: (Set<String> newSelection) {
                      setState(() {
                        selectedType = newSelection.first;
                        updateCategories();
                      });
                    },
                  ),
                ),
              ],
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

            // Account Selection
            const Text(
              'Akun',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: selectedAccountId,
              isExpanded: true,
              items: accounts
                  .map(
                    (acc) =>
                        DropdownMenuItem(value: acc.id, child: Text(acc.name)),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() => selectedAccountId = value);
              },
            ),
            const SizedBox(height: 24),

            // Category Selection
            const Text(
              'Kategori',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: selectedCategoryId,
              isExpanded: true,
              items: categories
                  .map(
                    (cat) =>
                        DropdownMenuItem(value: cat.id, child: Text(cat.name)),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() => selectedCategoryId = value);
              },
            ),
            const SizedBox(height: 24),

            // Date Selection
            const Text(
              'Tanggal',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ListTile(
              title: Text(selectedDate.toString().split(' ')[0]),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() => selectedDate = picked);
                }
              },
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

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveTransaction,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Simpan Transaksi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
