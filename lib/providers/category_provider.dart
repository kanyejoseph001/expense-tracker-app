import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/category.dart';
import 'transaction_provider.dart';

/// Currently highlighted category chip in the Budgets screen (`null` = all).
final selectedBudgetCategoryProvider =
    StateProvider<TransactionCategory?>((ref) => null);

/// Total expense amount per category for the current month.
final monthlyCategorySpendingProvider =
    Provider<Map<TransactionCategory, double>>((ref) {
  final transactions = ref.watch(transactionProvider);
  final now = DateTime.now();
  final monthStart = DateTime(now.year, now.month, 1);

  final Map<TransactionCategory, double> totals = {};
  for (final t in transactions) {
    if (t.isExpense && !t.date.isBefore(monthStart)) {
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
    }
  }
  return totals;
});
