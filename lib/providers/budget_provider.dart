import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/budget.dart';
import '../services/budget_service.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => HiveBudgetRepository(),
);

final budgetProvider =
    StateNotifierProvider<BudgetNotifier, List<Budget>>((ref) {
  final repository = ref.watch(budgetRepositoryProvider);
  return BudgetNotifier(repository);
});

class BudgetNotifier extends StateNotifier<List<Budget>> {
  final BudgetRepository _repository;

  BudgetNotifier(this._repository) : super([]) {
    reload();
  }

  void reload() {
    state = _repository.getAll();
  }

  Future<void> add(Budget budget) async {
    await _repository.save(budget);
    reload();
  }

  Future<void> update(Budget budget) async {
    await _repository.save(budget);
    reload();
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    reload();
  }
}
