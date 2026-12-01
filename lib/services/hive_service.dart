import 'package:hive_flutter/hive_flutter.dart';
import '../core/config/app_config.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/transaction.dart';

class HiveService {
  const HiveService._();

  static const String transactionsBox = 'transactions';
  static const String budgetsBox = 'budgets';
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TransactionAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(BudgetAdapter());
    }

    await Hive.openBox<Transaction>(transactionsBox);
    await Hive.openBox<Budget>(budgetsBox);
    await Hive.openBox(settingsBox);

    if (AppConfig.useDemoData) {
      final txBox = Hive.box<Transaction>(transactionsBox);
      if (txBox.isEmpty) {
        await _seedSampleTransactions(txBox);
      }

      final bBox = Hive.box<Budget>(budgetsBox);
      if (bBox.isEmpty) {
        await _seedSampleBudgets(bBox);
      }
    }
  }

  /// Restores the sample transactions and budgets for demo walkthroughs.
  static Future<void> resetDemoData() async {
    final txBox = Hive.box<Transaction>(transactionsBox);
    final bBox = Hive.box<Budget>(budgetsBox);
    await txBox.clear();
    await bBox.clear();
    await _seedSampleTransactions(txBox);
    await _seedSampleBudgets(bBox);
  }

  static Future<void> _seedSampleTransactions(Box<Transaction> box) async {
    final now = DateTime.now();

    final samples = [
      Transaction(
        id: 'demo-tx-1',
        title: 'Apple Store',
        amount: 1299.00,
        categoryIndex: TransactionCategory.technology.index,
        typeIndex: TransactionType.expense.index,
        date: now.subtract(const Duration(days: 1)),
        note: 'MacBook accessory upgrade',
      ),
      Transaction(
        id: 'demo-tx-2',
        title: 'Dividend Payout',
        amount: 450.25,
        categoryIndex: TransactionCategory.investment.index,
        typeIndex: TransactionType.income.index,
        date: now.subtract(const Duration(days: 2)),
        note: 'Quarterly ETF distribution',
      ),
      Transaction(
        id: 'demo-tx-3',
        title: 'The Gilded Fork',
        amount: 240.50,
        categoryIndex: TransactionCategory.dining.index,
        typeIndex: TransactionType.expense.index,
        date: now.subtract(const Duration(days: 2)),
        note: 'Client dinner',
      ),
      Transaction(
        id: 'demo-tx-4',
        title: 'Spotify Premium',
        amount: 9.99,
        categoryIndex: TransactionCategory.entertainment.index,
        typeIndex: TransactionType.expense.index,
        date: now.subtract(const Duration(days: 3)),
        isRecurring: true,
        recurringInterval: 'monthly',
      ),
      Transaction(
        id: 'demo-tx-5',
        title: 'Monthly Salary',
        amount: 5000.00,
        categoryIndex: TransactionCategory.salary.index,
        typeIndex: TransactionType.income.index,
        date: now.subtract(const Duration(days: 5)),
        isRecurring: true,
        recurringInterval: 'monthly',
      ),
      Transaction(
        id: 'demo-tx-6',
        title: 'City Metro Pass',
        amount: 85.00,
        categoryIndex: TransactionCategory.transport.index,
        typeIndex: TransactionType.expense.index,
        date: now.subtract(const Duration(days: 4)),
      ),
      Transaction(
        id: 'demo-tx-7',
        title: 'Whole Foods Market',
        amount: 164.20,
        categoryIndex: TransactionCategory.food.index,
        typeIndex: TransactionType.expense.index,
        date: now.subtract(const Duration(days: 6)),
      ),
    ];

    for (final t in samples) {
      await box.put(t.id, t);
    }
  }

  static Future<void> _seedSampleBudgets(Box<Budget> box) async {
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthEnd = DateTime(now.year, now.month + 1, 0);

    final samples = [
      Budget(
        id: 'demo-budget-food',
        categoryIndex: TransactionCategory.food.index,
        limitAmount: 500,
        startDate: monthStart,
        endDate: monthEnd,
        period: 'monthly',
      ),
      Budget(
        id: 'demo-budget-transport',
        categoryIndex: TransactionCategory.transport.index,
        limitAmount: 360,
        startDate: monthStart,
        endDate: monthEnd,
        period: 'monthly',
      ),
      Budget(
        id: 'demo-budget-dining',
        categoryIndex: TransactionCategory.dining.index,
        limitAmount: 500,
        startDate: monthStart,
        endDate: monthEnd,
        period: 'monthly',
      ),
      Budget(
        id: 'demo-budget-shopping',
        categoryIndex: TransactionCategory.shopping.index,
        limitAmount: 400,
        startDate: monthStart,
        endDate: monthEnd,
        period: 'monthly',
      ),
      Budget(
        id: 'demo-budget-tech',
        categoryIndex: TransactionCategory.technology.index,
        limitAmount: 1500,
        startDate: monthStart,
        endDate: monthEnd,
        period: 'monthly',
      ),
    ];

    for (final b in samples) {
      await box.put(b.id, b);
    }
  }
}
