import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction.dart';
import 'budget_provider.dart';
import 'transaction_provider.dart';

final balanceProvider = Provider<double>((ref) {
  final transactions = ref.watch(transactionProvider);
  return transactions.fold(0.0, (sum, t) => sum + t.signedAmount);
});

final totalIncomeProvider = Provider<double>((ref) {
  final transactions = ref.watch(transactionProvider);
  return transactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);
});

final totalExpenseProvider = Provider<double>((ref) {
  final transactions = ref.watch(transactionProvider);
  return transactions
      .where((t) => t.isExpense)
      .fold(0.0, (sum, t) => sum + t.amount);
});

final recentTransactionsProvider = Provider<List<Transaction>>((ref) {
  final transactions = ref.watch(transactionProvider);
  return transactions.take(5).toList();
});

final monthlySpentProvider = Provider<double>((ref) {
  final transactions = ref.watch(transactionProvider);
  final now = DateTime.now();
  final monthStart = DateTime(now.year, now.month, 1);

  return transactions
      .where((t) => t.isExpense && !t.date.isBefore(monthStart))
      .fold(0.0, (sum, t) => sum + t.amount);
});

final monthlyBudgetLimitProvider = Provider<double>((ref) {
  final budgets = ref.watch(budgetProvider);
  return budgets.fold(0.0, (sum, b) => sum + b.limitAmount);
});

final savingsRateProvider = Provider<double>((ref) {
  final income = ref.watch(totalIncomeProvider);
  final expense = ref.watch(totalExpenseProvider);
  if (income <= 0) return 0.0;
  return ((income - expense) / income) * 100;
});
