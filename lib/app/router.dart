import 'package:flutter/material.dart';
import '../features/auth/liveness_screen.dart';
import '../features/auth/verification_success_screen.dart';
import '../features/settings/change_password_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/transactions/add_transaction_screen.dart';
import '../features/transactions/captured_data_screen.dart';
import '../features/transactions/ledger_screen.dart';
import '../features/transactions/transactions_screen.dart';
import '../models/transaction.dart';
import '../shared/layouts/main_layout.dart';

class AppRoutes {
  const AppRoutes._();

  static const String splash = '/';
  static const String liveness = '/liveness';
  static const String verificationSuccess = '/verification-success';
  static const String dashboard = '/dashboard';
  static const String addTransaction = '/add-transaction';
  static const String capturedData = '/captured-data';
  static const String ledger = '/ledger';
  static const String transactions = '/transactions';
  static const String changePassword = '/change-password';
}

class AddTransactionArgs {
  final int initialTabIndex;
  final TransactionType initialType;

  const AddTransactionArgs({
    this.initialTabIndex = 0,
    this.initialType = TransactionType.expense,
  });
}

class AppRouter {
  const AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute<void>(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
      case AppRoutes.liveness:
        return MaterialPageRoute<void>(
          builder: (_) => const LivenessScreen(),
          settings: settings,
        );
      case AppRoutes.verificationSuccess:
        return MaterialPageRoute<void>(
          builder: (_) => const VerificationSuccessScreen(),
          settings: settings,
        );
      case AppRoutes.dashboard:
        return MaterialPageRoute<void>(
          builder: (_) => const MainLayout(),
          settings: settings,
        );
      case AppRoutes.addTransaction:
        final args = settings.arguments;
        if (args is AddTransactionArgs) {
          return MaterialPageRoute<void>(
            builder: (_) => AddTransactionScreen(
              initialTabIndex: args.initialTabIndex,
              initialType: args.initialType,
            ),
            settings: settings,
          );
        }
        if (args is int) {
          return MaterialPageRoute<void>(
            builder: (_) => AddTransactionScreen(initialTabIndex: args),
            settings: settings,
          );
        }
        return MaterialPageRoute<void>(
          builder: (_) => const AddTransactionScreen(),
          settings: settings,
        );
      case AppRoutes.capturedData:
        return MaterialPageRoute<void>(
          builder: (_) => const CapturedDataScreen(),
          settings: settings,
        );
      case AppRoutes.ledger:
        return MaterialPageRoute<void>(
          builder: (_) => const LedgerScreen(),
          settings: settings,
        );
      case AppRoutes.transactions:
        return MaterialPageRoute<void>(
          builder: (_) => const TransactionsScreen(),
          settings: settings,
        );
      case AppRoutes.changePassword:
        return MaterialPageRoute<void>(
          builder: (_) => const ChangePasswordScreen(),
          settings: settings,
        );
      default:
        return MaterialPageRoute<void>(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );
    }
  }
}
