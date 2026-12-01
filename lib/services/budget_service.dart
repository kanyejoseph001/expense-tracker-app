import 'package:hive_flutter/hive_flutter.dart';
import '../models/budget.dart';
import 'hive_service.dart';

/// Abstraction over budget persistence.
///
/// Swap [HiveBudgetRepository] for a backend API implementation when going live.
abstract class BudgetRepository {
  List<Budget> getAll();
  Future<void> save(Budget budget);
  Future<void> delete(String id);
}

class HiveBudgetRepository implements BudgetRepository {
  Box<Budget> get _box => Hive.box<Budget>(HiveService.budgetsBox);

  @override
  List<Budget> getAll() {
    return _box.values.toList();
  }

  @override
  Future<void> save(Budget budget) async {
    await _box.put(budget.id, budget);
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
