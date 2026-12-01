import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction.dart';
import 'hive_service.dart';

/// Abstraction over transaction persistence.
///
/// Swap [HiveTransactionRepository] for a REST, GraphQL, or Firebase
/// implementation when taking the app live.
abstract class TransactionRepository {
  List<Transaction> getAll();
  Future<void> save(Transaction transaction);
  Future<void> delete(String id);
}

class HiveTransactionRepository implements TransactionRepository {
  Box<Transaction> get _box => Hive.box<Transaction>(HiveService.transactionsBox);

  @override
  List<Transaction> getAll() {
    return _box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<void> save(Transaction transaction) async {
    await _box.put(transaction.id, transaction);
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
