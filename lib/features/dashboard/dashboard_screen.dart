import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../models/category.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/settings_provider.dart';
import '../../shared/layouts/main_layout.dart';
import '../../shared/widgets/app_bar.dart';
import 'widgets/balance_card.dart';
import 'widgets/quick_action_fab.dart';
import 'widgets/recent_transactions.dart';
import 'widgets/spending_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      appBar: SovereignAppBar(),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BalanceCard(),
            SizedBox(height: 24),
            _AllocationsSection(),
            SizedBox(height: 24),
            SpendingChart(),
            SizedBox(height: 24),
            RecentTransactions(),
            SizedBox(height: 100),
          ],
        ),
      ),
      floatingActionButton: QuickActionFab(),
    );
  }
}

class _AllocationsSection extends ConsumerWidget {
  const _AllocationsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetProvider);
    final spending = ref.watch(monthlyCategorySpendingProvider);
    final currencyCode = ref.watch(currencyCodeProvider);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Allocations',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () => ref.read(bottomNavProvider.notifier).state = 1,
              child: Text(
                'View All',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (budgets.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'No budget allocations yet. Tap "View All" to create one.',
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          )
        else
          SizedBox(
            height: 146,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: budgets.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final budget = budgets[index];
                final cat = TransactionCategory.values[budget.categoryIndex];
                final spent = spending[cat] ?? 0;
                final left = budget.limitAmount - spent;
                final progress = budget.limitAmount > 0
                    ? (spent / budget.limitAmount).clamp(0.0, 1.0)
                    : 0.0;
                return _AllocationCard(
                  category: cat,
                  spent: spent,
                  left: left,
                  progress: progress,
                  currencyCode: currencyCode,
                );
              },
            ),
          ),
      ],
    );
  }
}

class _AllocationCard extends StatelessWidget {
  final TransactionCategory category;
  final double spent;
  final double left;
  final double progress;
  final String currencyCode;

  const _AllocationCard({
    required this.category,
    required this.spent,
    required this.left,
    required this.progress,
    required this.currencyCode,
  });

  @override
  Widget build(BuildContext context) {
    final isOverBudget = left < 0;

    return Container(
      width: 140,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(category.icon, color: category.color, size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                category.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                CurrencyFormatter.format(
                  spent,
                  currencyCode: currencyCode,
                  decimalDigits: 0,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isOverBudget ? AppColors.expense : category.color,
                  ),
                  minHeight: 4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${CurrencyFormatter.format(left.abs(), currencyCode: currencyCode, decimalDigits: 0)} ${isOverBudget ? 'OVER' : 'LEFT'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: isOverBudget
                      ? AppColors.expense
                      : AppColors.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
