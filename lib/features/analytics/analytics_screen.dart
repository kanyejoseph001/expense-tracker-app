import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../providers/balance_provider.dart';
import '../../providers/settings_provider.dart';
import '../../shared/layouts/main_layout.dart';
import '../../shared/widgets/app_bar.dart';
import 'widgets/bar_chart_widget.dart';
import 'widgets/pie_chart_widget.dart';
import 'widgets/trend_chart_widget.dart';

final insightsTabProvider = StateProvider<int>((ref) => 2);

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedPeriod = ref.watch(insightsTabProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SovereignAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            const _TabSwitcher(),
            const SizedBox(height: 20),
            SpendingVelocityBarChart(periodMode: selectedPeriod),
            const SizedBox(height: 12),
            const _BudgetRemainingPill(),
            const SizedBox(height: 28),
            _buildMonthlyOverviewLabel(),
            const SizedBox(height: 8),
            _buildCurrentMonthTitle(),
            const SizedBox(height: 8),
            const _MonthlyOverviewText(),
            const SizedBox(height: 20),
            const _TotalSpentCard(),
            const SizedBox(height: 16),
            const AllocationDonutCard(),
            const SizedBox(height: 24),
            const _SmartSuggestionsSection(),
            const SizedBox(height: 20),
            const SmartAllocationGoalCard(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PERFORMANCE ANALYTICS',
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Financial Insights',
          style: GoogleFonts.inter(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildMonthlyOverviewLabel() {
    return Text(
      'MONTHLY OVERVIEW',
      style: GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 1.4,
      ),
    );
  }

  Widget _buildCurrentMonthTitle() {
    final month = DateFormatter.monthName(DateTime.now());
    return Text(
      '$month Budgets',
      style: GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
        height: 1.1,
      ),
    );
  }
}

class _TabSwitcher extends ConsumerWidget {
  const _TabSwitcher();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(insightsTabProvider);
    const tabs = ['Daily', 'Weekly', 'Monthly'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final isSelected = selected == i;
          return Expanded(
            child: GestureDetector(
              onTap: () => ref.read(insightsTabProvider.notifier).state = i,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.navy : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    tabs[i],
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color:
                          isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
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
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppColors.primary,
                  size: 16,
                ),
              ),
              const SizedBox(width: 10),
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
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyOverviewText extends ConsumerWidget {
  const _MonthlyOverviewText();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalLimit = ref.watch(monthlyBudgetLimitProvider);
    final totalSpent = ref.watch(monthlySpentProvider);
    final percent = totalLimit > 0
        ? ((totalSpent / totalLimit) * 100).toStringAsFixed(0)
        : '0';

    return RichText(
      text: TextSpan(
        style: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.textSecondary,
          height: 1.6,
        ),
        children: [
          const TextSpan(text: "You've utilized "),
          TextSpan(
            text: '$percent%',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const TextSpan(
            text:
                " of your total monthly allowance. Your trajectory suggests you'll remain within limits by month-end.",
          ),
        ],
      ),
    );
  }
}

class _TotalSpentCard extends ConsumerWidget {
  const _TotalSpentCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalLimit = ref.watch(monthlyBudgetLimitProvider);
    final totalSpent = ref.watch(monthlySpentProvider);
    final currencyCode = ref.watch(currencyCodeProvider);
    final progress =
        totalLimit > 0 ? (totalSpent / totalLimit).clamp(0.0, 1.0) : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Spent',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            CurrencyFormatter.format(totalSpent, currencyCode: currencyCode),
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'of ${CurrencyFormatter.format(totalLimit, currencyCode: currencyCode)} total budget',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.navy),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmartSuggestionsSection extends ConsumerWidget {
  const _SmartSuggestionsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currencyCode = ref.watch(currencyCodeProvider);
    final symbol = CurrencyFormatter.symbolFor(currencyCode);

    final suggestions = [
      _Suggestion(
        icon: Icons.auto_awesome,
        title: 'Optimize Subscriptions',
        badge: 'HIGH IMPACT',
        badgeColor: AppColors.amberAccent,
        badgeTextColor: const Color(0xFF7A5800),
        description:
            'Review recurring charges in your ledger to trim unused monthly plans (~${symbol}34.99/mo).',
        cta: 'Open Ledger',
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.ledger),
      ),
      _Suggestion(
        icon: Icons.swap_horiz,
        title: 'Rebalance Budgets',
        badge: 'STRATEGY',
        badgeColor: AppColors.primary.withValues(alpha: 0.15),
        badgeTextColor: AppColors.primary,
        description:
            'Adjust category caps based on this month\'s spending velocity.',
        cta: 'Review Budgets',
        onTap: () => ref.read(bottomNavProvider.notifier).state = 1,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Smart Suggestions',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),
        ...suggestions.map((s) => _SuggestionCard(suggestion: s)),
      ],
    );
  }
}

class _Suggestion {
  final IconData icon;
  final String title;
  final String badge;
  final Color badgeColor;
  final Color badgeTextColor;
  final String description;
  final String cta;
  final VoidCallback onTap;

  const _Suggestion({
    required this.icon,
    required this.title,
    required this.badge,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.description,
    required this.cta,
    required this.onTap,
  });
}

class _SuggestionCard extends StatelessWidget {
  final _Suggestion suggestion;

  const _SuggestionCard({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: suggestion.onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(suggestion.icon, color: AppColors.navy, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    suggestion.title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: suggestion.badgeColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    suggestion.badge,
                    style: GoogleFonts.inter(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: suggestion.badgeTextColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              suggestion.description,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  suggestion.cta,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: AppColors.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
