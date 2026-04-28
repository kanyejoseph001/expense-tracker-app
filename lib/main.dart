import 'package:expense_tracker_app/features/auth/verification_success_screen.dart';
import 'package:expense_tracker_app/features/transactions/add_transaction_screen.dart';
import 'package:expense_tracker_app/features/transactions/captured_data_screen.dart';
import 'package:expense_tracker_app/features/transactions/ledger_screen.dart';
import 'package:expense_tracker_app/shared/layouts/main_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app/theme.dart';
import 'services/hive_service.dart';
import 'features/splash/splash_screen.dart';
import 'features/auth/liveness_screen.dart';
import 'features/dashboard/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sovereign Ledger',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/liveness': (_) => const LivenessScreen(),
        '/verification-success': (_) => const VerificationSuccessScreen(),
        '/dashboard': (_) => const MainLayout(),
        '/add-transaction': (_) => const AddTransactionScreen(),
        '/captured-data': (_) => const CapturedDataScreen(),
        '/ledger': (_) => const LedgerScreen(),
      },
    );
  }
}
