import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/budget.dart';
import '../services/hive_service.dart';

final budgetProvider =
    StateNotifierProvider<BudgetNotifier, List<Budget>>(
        (ref) => BudgetNotifier());

class BudgetNotifier extends StateNotifier<List<Budget>> {
  BudgetNotifier() : super([]) {
    _load();
  }

  void _load() {
    final box = Hive.box<Budget>(HiveService.budgetsBox);
    state = box.values.toList();
  }

  Future<void> add(Budget budget) async {
    final box = Hive.box<Budget>(HiveService.budgetsBox);
    await box.put(budget.id, budget);
    _load();
  }

  Future<void> delete(String id) async {
    final box = Hive.box<Budget>(HiveService.budgetsBox);
    await box.delete(id);
    _load();
  }
}