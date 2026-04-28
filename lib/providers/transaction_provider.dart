import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction.dart';
import '../services/hive_service.dart';

final transactionProvider =
    StateNotifierProvider<TransactionNotifier, List<Transaction>>(
        (ref) => TransactionNotifier());

class TransactionNotifier extends StateNotifier<List<Transaction>> {
  TransactionNotifier() : super([]) {
    _load();
  }

  void _load() {
    final box = Hive.box<Transaction>(HiveService.transactionsBox);
    state = box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> add(Transaction t) async {
    final box = Hive.box<Transaction>(HiveService.transactionsBox);
    await box.put(t.id, t);
    _load();
  }

  Future<void> delete(String id) async {
    final box = Hive.box<Transaction>(HiveService.transactionsBox);
    await box.delete(id);
    _load();
  }

  Future<void> update(Transaction t) async {
    final box = Hive.box<Transaction>(HiveService.transactionsBox);
    await box.put(t.id, t);
    _load();
  }
}

// Derived providers
final balanceProvider = Provider<double>((ref) {
  final transactions = ref.watch(transactionProvider);
  return transactions.fold(0.0, (sum, t) => sum + t.signedAmount);
});

final totalIncomeProvider = Provider<double>((ref) {
  final transactions = ref.watch(transactionProvider);
  return transactions.where((t) => t.isIncome).fold(0.0, (sum, t) => sum + t.amount);
});

final totalExpenseProvider = Provider<double>((ref) {
  final transactions = ref.watch(transactionProvider);
  return transactions.where((t) => t.isExpense).fold(0.0, (sum, t) => sum + t.amount);
});

final recentTransactionsProvider = Provider<List<Transaction>>((ref) {
  final transactions = ref.watch(transactionProvider);
  return transactions.take(5).toList();
});