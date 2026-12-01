import 'package:expense_tracker_app/core/utils/currency_formatter.dart';
import 'package:expense_tracker_app/core/utils/export_helper.dart';
import 'package:expense_tracker_app/models/budget.dart';
import 'package:expense_tracker_app/models/category.dart';
import 'package:expense_tracker_app/models/recurring_transaction.dart';
import 'package:expense_tracker_app/models/transaction.dart';
import 'package:expense_tracker_app/providers/balance_provider.dart';
import 'package:expense_tracker_app/providers/budget_provider.dart';
import 'package:expense_tracker_app/providers/transaction_provider.dart';
import 'package:expense_tracker_app/services/budget_service.dart';
import 'package:expense_tracker_app/services/transaction_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryTransactionRepository implements TransactionRepository {
  final Map<String, Transaction> _store = {};

  @override
  List<Transaction> getAll() =>
      _store.values.toList()..sort((a, b) => b.date.compareTo(a.date));

  @override
  Future<void> save(Transaction transaction) async {
    _store[transaction.id] = transaction;
  }

  @override
  Future<void> delete(String id) async {
    _store.remove(id);
  }
}

class _InMemoryBudgetRepository implements BudgetRepository {
  final Map<String, Budget> _store = {};

  @override
  List<Budget> getAll() => _store.values.toList();

  @override
  Future<void> save(Budget budget) async {
    _store[budget.id] = budget;
  }

  @override
  Future<void> delete(String id) async {
    _store.remove(id);
  }
}

void main() {
  group('CurrencyFormatter', () {
    test('formats supported currency symbols', () {
      expect(CurrencyFormatter.symbolFor('USD'), '\$');
      expect(CurrencyFormatter.symbolFor('EUR'), '€');
      expect(CurrencyFormatter.symbolFor('GBP'), '£');
      expect(CurrencyFormatter.format(1250.5, currencyCode: 'EUR'), '€1,250.50');
    });
  });

  group('ExportHelper', () {
    test('serializes transactions to CSV', () {
      final csv = ExportHelper.transactionsToCsv([
        Transaction(
          id: 'tx-1',
          title: 'Coffee',
          amount: 4.5,
          categoryIndex: TransactionCategory.dining.index,
          typeIndex: TransactionType.expense.index,
          date: DateTime(2026, 1, 15),
          note: 'Morning brew',
        ),
      ]);

      expect(csv, contains('ID,Title,Type,Category,Amount,Date,Note'));
      expect(csv, contains('tx-1,Coffee,expense,Dining,4.50,2026-01-15'));
    });
  });

  group('RecurringIntervalExtension', () {
    test('parses keys with monthly fallback', () {
      expect(RecurringIntervalExtension.fromKey('daily'), RecurringInterval.daily);
      expect(RecurringIntervalExtension.fromKey('weekly'), RecurringInterval.weekly);
      expect(RecurringIntervalExtension.fromKey(null), RecurringInterval.monthly);
    });
  });

  group('Riverpod state & repositories', () {
    test('calculates balance, income, expense, and savings rate', () async {
      final txRepo = _InMemoryTransactionRepository();
      final budgetRepo = _InMemoryBudgetRepository();
      final container = ProviderContainer(
        overrides: [
          transactionRepositoryProvider.overrideWithValue(txRepo),
          budgetRepositoryProvider.overrideWithValue(budgetRepo),
        ],
      );
      addTearDown(container.dispose);

      final txNotifier = container.read(transactionProvider.notifier);
      final now = DateTime.now();

      await txNotifier.add(
        Transaction(
          id: '1',
          title: 'Salary',
          amount: 2000,
          categoryIndex: TransactionCategory.salary.index,
          typeIndex: TransactionType.income.index,
          date: now,
        ),
      );
      await txNotifier.add(
        Transaction(
          id: '2',
          title: 'Groceries',
          amount: 500,
          categoryIndex: TransactionCategory.food.index,
          typeIndex: TransactionType.expense.index,
          date: now,
        ),
      );

      expect(container.read(totalIncomeProvider), 2000);
      expect(container.read(totalExpenseProvider), 500);
      expect(container.read(balanceProvider), 1500);
      expect(container.read(savingsRateProvider), 75);

      await txNotifier.delete('2');
      expect(container.read(balanceProvider), 2000);

      final budgetNotifier = container.read(budgetProvider.notifier);
      await budgetNotifier.add(
        Budget(
          id: 'b1',
          categoryIndex: TransactionCategory.food.index,
          limitAmount: 600,
          startDate: now,
          endDate: now.add(const Duration(days: 30)),
          period: 'monthly',
        ),
      );
      expect(container.read(monthlyBudgetLimitProvider), 600);
    });
  });
}
