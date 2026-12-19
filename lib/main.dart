import 'package:flutter/material.dart';
import 'package:pocket_khata/core/theme/app_theme.dart';
import 'package:pocket_khata/providers/category_provider.dart';
import 'package:pocket_khata/providers/dashboard_provider.dart';
import 'package:pocket_khata/providers/repayment_provider.dart';
import 'package:pocket_khata/providers/reports_provider.dart';
import 'package:pocket_khata/providers/settings_provider.dart';
import 'package:pocket_khata/providers/transaction_provider.dart';
import 'package:pocket_khata/providers/udhaar_provider.dart';
import 'package:pocket_khata/screens/home/home_screen.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => DashboardProvider()..loadDashboard(),
        ),
        ChangeNotifierProvider(create: (_) => ReportsProvider()..loadReport()),
        ChangeNotifierProvider(create: (_) => UdhaarProvider()..loadUdhaar()),
        ChangeNotifierProvider(create: (_) => RepaymentProvider()),
        ChangeNotifierProvider(
          create: (_) => SettingsProvider()..loadSettings(),
        ),
        ChangeNotifierProvider(
          create: (_) => CategoryProvider()..loadCategories(),
        ),
        ChangeNotifierProvider(
          create: (_) => TransactionProvider()..loadTransactions(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const HomeScreen(),
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
    );
  }
}
