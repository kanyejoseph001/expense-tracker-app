import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction.dart';
import '../models/budget.dart';

class HiveService {
  static const String transactionsBox = 'transactions';
  static const String budgetsBox = 'budgets';
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(BudgetAdapter());

    await Hive.openBox<Transaction>(transactionsBox);
    await Hive.openBox<Budget>(budgetsBox);
    await Hive.openBox(settingsBox);

    final box = Hive.box<Transaction>(transactionsBox);
    if (box.isEmpty) await _seedSampleData();
  }

  static Future<void> _seedSampleData() async {
    final box = Hive.box<Transaction>(transactionsBox);
    final now = DateTime.now();

    final samples = [
      Transaction(
        id: '1',
        title: 'Apple Store',
        amount: 1299.00,
        categoryIndex: 6,
        typeIndex: 1,
        date: now.subtract(const Duration(days: 1)),
      ),
      Transaction(
        id: '2',
        title: 'Dividend Payout',
        amount: 450.25,
        categoryIndex: 5,
        typeIndex: 0,
        date: now.subtract(const Duration(days: 2)),
      ),
      Transaction(
        id: '3',
        title: 'The Gilded Fork',
        amount: 240.50,
        categoryIndex: 2,
        typeIndex: 1,
        date: now.subtract(const Duration(days: 2)),
      ),
      Transaction(
        id: '4',
        title: 'Spotify Premium',
        amount: 9.99,
        categoryIndex: 7,
        typeIndex: 1,
        date: now.subtract(const Duration(days: 3)),
      ),
      Transaction(
        id: '5',
        title: 'Monthly Salary',
        amount: 5000.00,
        categoryIndex: 4,
        typeIndex: 0,
        date: now.subtract(const Duration(days: 5)),
      ),
    ];

    for (final t in samples) {
      await box.put(t.id, t);
    }
  }
}