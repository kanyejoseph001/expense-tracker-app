import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../../app/theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/budget.dart';
import '../../models/category.dart';
import '../../providers/balance_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/settings_provider.dart';
import '../../shared/widgets/app_bar.dart';
import '../../shared/widgets/confirmation_dialog.dart';
import '../analytics/widgets/bar_chart_widget.dart';
import 'widgets/budget_progress_card.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SovereignAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _MonthlyBurnCard(),
            const SizedBox(height: 24),
            const SpendingVelocityBarChart(periodMode: 0),
            const SizedBox(height: 16),
            const _BudgetRemainingPill(),
            const SizedBox(height: 28),
            _CategoryChipsRow(onNewTap: () => _showAddBudget(context)),
            const SizedBox(height: 16),
            _AddCategoryButton(onTap: () => _showAddBudget(context)),
            const SizedBox(height: 20),
            const _CategoriesList(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  void _showAddBudget(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddBudgetSheet(),
    );
  }
}

class _MonthlyBurnCard extends ConsumerWidget {
  const _MonthlyBurnCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalLimit = ref.watch(monthlyBudgetLimitProvider);
    final totalSpent = ref.watch(monthlySpentProvider);
    final currencyCode = ref.watch(currencyCodeProvider);

    final progress =
        totalLimit > 0 ? (totalSpent / totalLimit).clamp(0.0, 1.0) : 0.0;
    final left = totalLimit - totalSpent;
    final percent = (progress * 100).toStringAsFixed(0);
    final isOnTrack = progress < 0.8;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'MONTHLY BURN',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white60,
                  letterSpacing: 1.2,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isOnTrack
                      ? AppColors.badge.withValues(alpha: 0.2)
                      : AppColors.expense.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isOnTrack
                        ? AppColors.badge.withValues(alpha: 0.6)
                        : AppColors.expense.withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  isOnTrack ? 'ON TRACK' : 'OVER BUDGET',
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: isOnTrack ? AppColors.badge : AppColors.expense,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            CurrencyFormatter.format(totalSpent, currencyCode: currencyCode),
            style: GoogleFonts.inter(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(
                isOnTrack ? const Color(0xFF7EB8F7) : AppColors.expense,
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$percent% of ${CurrencyFormatter.format(totalLimit, currencyCode: currencyCode)} limit',
                style: GoogleFonts.inter(fontSize: 11, color: Colors.white54),
              ),
              Text(
                '${CurrencyFormatter.format(left.abs(), currencyCode: currencyCode)} ${left < 0 ? 'over' : 'left'}',
                style: GoogleFonts.inter(fontSize: 11, color: Colors.white54),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetRemainingPill extends ConsumerWidget {
  const _BudgetRemainingPill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalLimit = ref.watch(monthlyBudgetLimitProvider);
    final totalSpent = ref.watch(monthlySpentProvider);
    final currencyCode = ref.watch(currencyCodeProvider);
    final remaining = (totalLimit - totalSpent).clamp(0.0, double.infinity);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.primary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Budget Remaining',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          Text(
            CurrencyFormatter.format(remaining, currencyCode: currencyCode),
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChipsRow extends ConsumerWidget {
  final VoidCallback onNewTap;

  const _CategoryChipsRow({required this.onNewTap});

  static const List<TransactionCategory> _chips = [
    TransactionCategory.food,
    TransactionCategory.transport,
    TransactionCategory.dining,
    TransactionCategory.shopping,
    TransactionCategory.technology,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedBudgetCategoryProvider);

    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _chips.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          if (index == _chips.length) {
            return GestureDetector(
              onTap: onNewTap,
              child: Container(
                width: 68,
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.add,
                        size: 20, color: AppColors.textSecondary),
                    const SizedBox(height: 4),
                    Text(
                      'New',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final cat = _chips[index];
          final isSelected = selectedCategory == cat;

          return GestureDetector(
            onTap: () {
              ref.read(selectedBudgetCategoryProvider.notifier).state =
                  isSelected ? null : cat;
            },
            child: Container(
              width: 72,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.navy : AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? AppColors.navy : Colors.grey.shade200,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    cat.icon,
                    size: 20,
                    color: isSelected ? Colors.white : cat.color,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    cat.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color:
                          isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AddCategoryButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddCategoryButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.add, size: 18),
        label: Text(
          'Add New Category',
          style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

class _CategoriesList extends ConsumerWidget {
  const _CategoriesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetProvider);
    final selectedCategory = ref.watch(selectedBudgetCategoryProvider);
    final spending = ref.watch(monthlyCategorySpendingProvider);
    final currencyCode = ref.watch(currencyCodeProvider);

    final visibleBudgets = selectedCategory == null
        ? budgets
        : budgets
            .where((b) => b.categoryIndex == selectedCategory.index)
            .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Categories',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            if (selectedCategory != null)
              TextButton(
                onPressed: () =>
                    ref.read(selectedBudgetCategoryProvider.notifier).state =
                        null,
                child: Text(
                  'SHOW ALL',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (visibleBudgets.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                selectedCategory == null
                    ? 'No budgets set yet.\nTap "Add New Category" to get started.'
                    : 'No budget set for ${selectedCategory.label}.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
            ),
          )
        else
          ...visibleBudgets.map((budget) {
            final cat = TransactionCategory.values[budget.categoryIndex];
            final spent = spending[cat] ?? 0;

            return BudgetProgressCard(
              category: cat,
              spent: spent,
              limit: budget.limitAmount,
              currencyCode: currencyCode,
              onDelete: () async {
                final confirmed = await ConfirmationDialog.show(
                  context,
                  title: 'Delete Budget',
                  message: 'Remove the ${cat.label} budget limit?',
                  confirmLabel: 'Delete',
                );
                if (confirmed) {
                  await ref.read(budgetProvider.notifier).delete(budget.id);
                }
              },
            );
          }),
      ],
    );
  }
}

class AddBudgetSheet extends ConsumerStatefulWidget {
  const AddBudgetSheet({super.key});

  @override
  ConsumerState<AddBudgetSheet> createState() => _AddBudgetSheetState();
}

class _AddBudgetSheetState extends ConsumerState<AddBudgetSheet> {
  final _amountController = TextEditingController();
  TransactionCategory _selectedCategory = TransactionCategory.food;
  String _period = 'monthly';

  @override
  Widget build(BuildContext context) {
    final currencyCode = ref.watch(currencyCodeProvider);
    final symbol = CurrencyFormatter.symbolFor(currencyCode);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Set Budget',
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Category',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 60,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: TransactionCategory.values.map((cat) {
                final isSelected = _selectedCategory == cat;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.navy : AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          cat.icon,
                          size: 16,
                          color: isSelected ? Colors.white : cat.color,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          cat.label,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Budget Limit',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: '0.00',
              prefixText: '$symbol ',
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Period',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: ['weekly', 'monthly'].map((p) {
              final isSelected = _period == p;
              return GestureDetector(
                onTap: () => setState(() => _period = p),
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.navy : AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    p[0].toUpperCase() + p.substring(1),
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.navy,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Save Budget',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) return;

    final now = DateTime.now();
    final budget = Budget(
      id: const Uuid().v4(),
      categoryIndex: _selectedCategory.index,
      limitAmount: amount,
      startDate: now,
      endDate: _period == 'monthly'
          ? DateTime(now.year, now.month + 1, now.day)
          : now.add(const Duration(days: 7)),
      period: _period,
    );
    ref.read(budgetProvider.notifier).add(budget);
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
}
