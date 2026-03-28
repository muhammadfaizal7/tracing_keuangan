import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tracing_keuangan/controllers/index.dart';
import 'package:tracing_keuangan/screens/dashboard_screen.dart';
import 'package:tracing_keuangan/services/hive_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await HiveService.initHive();

  // Initialize Hive
  await HiveService.initHive();

  // Register GetX Controllers
  Get.put(AccountController());
  Get.put(TransactionController());
  Get.put(GoalController());

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Tracing Keuangan',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
    );
  }
}
