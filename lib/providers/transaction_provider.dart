import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/transaction.dart';
import '../services/transaction_service.dart';

export 'balance_provider.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => HiveTransactionRepository(),
);

final transactionProvider =
    StateNotifierProvider<TransactionNotifier, List<Transaction>>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return TransactionNotifier(repository);
});

class TransactionNotifier extends StateNotifier<List<Transaction>> {
  final TransactionRepository _repository;

  TransactionNotifier(this._repository) : super([]) {
    reload();
  }

  void reload() {
    state = _repository.getAll();
  }

  Future<void> add(Transaction transaction) async {
    await _repository.save(transaction);
    reload();
  }

  Future<void> addAll(List<Transaction> transactions) async {
    for (final transaction in transactions) {
      await _repository.save(transaction);
    }
    reload();
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    reload();
  }

  Future<void> update(Transaction transaction) async {
    await _repository.save(transaction);
    reload();
  }
}
