import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../app/theme.dart';
import '../../models/category.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/budget_provider.dart';

// Tab provider
final insightsTabProvider = StateProvider<int>((ref) => 2); // 0=Daily,1=Weekly,2=Monthly

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            const _TabSwitcher(),
            const SizedBox(height: 20),
            const _SpendingVelocityCard(),
            const SizedBox(height: 12),
            const _BudgetRemainingPill(),
            const SizedBox(height: 28),
            _buildMonthlyOverviewLabel(),
            const SizedBox(height: 8),
            _buildSeptemberTitle(),
            const SizedBox(height: 8),
            const _MonthlyOverviewText(),
            const SizedBox(height: 20),
            const _TotalSpentCard(),
            const SizedBox(height: 16),
            const _AllocationCard(),
            const SizedBox(height: 24),
            const _SmartSuggestionsSection(),
            const SizedBox(height: 20),
            const _SmartAllocationCard(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.card,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(10),
        child: CircleAvatar(
          backgroundColor: AppColors.navy,
          child: const Icon(Icons.account_balance_wallet,
              color: Colors.white, size: 16),
        ),
      ),
      title: Text(
        'Sovereign Ledger',
        style: GoogleFonts.inter(
          fontWeight: FontWeight.w700,
          fontSize: 16,
          color: AppColors.navy,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none, color: AppColors.navy),
          onPressed: () {},
        ),
      ],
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

  Widget _buildSeptemberTitle() {
    final month = DateFormat('MMMM').format(DateTime.now());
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

// --- Tab Switcher ---
class _TabSwitcher extends ConsumerWidget {
  const _TabSwitcher();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(insightsTabProvider);
    final tabs = ['Daily', 'Weekly', 'Monthly'];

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
                      color: isSelected ? Colors.white : AppColors.textSecondary,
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

// --- Spending Velocity Card ---
class _SpendingVelocityCard extends ConsumerWidget {
  const _SpendingVelocityCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionProvider);
    final now = DateTime.now();
    final weekday = now.weekday;
    final monday = now.subtract(Duration(days: weekday - 1));

    final dailySpend = List.generate(7, (i) {
      final day = monday.add(Duration(days: i));
      return transactions
          .where((t) =>
              t.isExpense &&
              t.date.year == day.year &&
              t.date.month == day.month &&
              t.date.day == day.day)
          .fold(0.0, (sum, t) => sum + t.amount);
    });

    final maxSpend =
        dailySpend.reduce((a, b) => a > b ? a : b).clamp(1.0, double.infinity);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Spending Velocity',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Trend relative to baseline',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.badge.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.arrow_downward,
                        size: 12, color: AppColors.badge),
                    const SizedBox(width: 2),
                    Text(
                      '12.4%',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.badge,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 130,
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = [
                          'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'
                        ];
                        final i = value.toInt();
                        if (i < 0 || i >= days.length) return const SizedBox();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(days[i],
                              style: GoogleFonts.inter(
                                  fontSize: 9,
                                  color: AppColors.textSecondary)),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(
                  7,
                  (i) => BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: dailySpend[i] == 0
                            ? maxSpend * 0.1
                            : dailySpend[i],
                        color: dailySpend[i] >= maxSpend * 0.8
                            ? AppColors.navy
                            : AppColors.navy.withOpacity(0.3),
                        width: 18,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6)),
                      ),
                    ],
                  ),
                ),
                maxY: maxSpend * 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Budget Remaining Pill ---
class _BudgetRemainingPill extends ConsumerWidget {
  const _BudgetRemainingPill();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetProvider);
    final transactions = ref.watch(transactionProvider);
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final totalLimit = budgets.fold(0.0, (sum, b) => sum + b.limitAmount);
    final totalSpent = transactions
        .where((t) => t.isExpense && t.date.isAfter(monthStart))
        .fold(0.0, (sum, t) => sum + t.amount);
    final remaining = (totalLimit - totalSpent).clamp(0, double.infinity);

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
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.account_balance_wallet_outlined,
                    color: AppColors.primary, size: 16),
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
            formatter.format(remaining),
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

// --- Monthly Overview Text ---
class _MonthlyOverviewText extends ConsumerWidget {
  const _MonthlyOverviewText();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetProvider);
    final transactions = ref.watch(transactionProvider);
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final totalLimit = budgets.fold(0.0, (sum, b) => sum + b.limitAmount);
    final totalSpent = transactions
        .where((t) => t.isExpense && t.date.isAfter(monthStart))
        .fold(0.0, (sum, t) => sum + t.amount);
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

// --- Total Spent Card ---
class _TotalSpentCard extends ConsumerWidget {
  const _TotalSpentCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetProvider);
    final transactions = ref.watch(transactionProvider);
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final totalLimit = budgets.fold(0.0, (sum, b) => sum + b.limitAmount);
    final totalSpent = transactions
        .where((t) => t.isExpense && t.date.isAfter(monthStart))
        .fold(0.0, (sum, t) => sum + t.amount);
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
            formatter.format(totalSpent),
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'of ${formatter.format(totalLimit)} total budget',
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
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.navy),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Allocation Donut Card ---
class _AllocationCard extends ConsumerWidget {
  const _AllocationCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionProvider);

    // Build allocation by category group
    final Map<String, double> groups = {
      'Housing & Utilities': 0,
      'Investments': 0,
      'Lifestyle': 0,
      'Others': 0,
    };

    for (final t in transactions.where((t) => t.isExpense)) {
      switch (t.category) {
        case TransactionCategory.food:
        case TransactionCategory.health:
          groups['Housing & Utilities'] =
              groups['Housing & Utilities']! + t.amount;
          break;
        case TransactionCategory.investment:
        case TransactionCategory.salary:
          groups['Investments'] = groups['Investments']! + t.amount;
          break;
        case TransactionCategory.dining:
        case TransactionCategory.entertainment:
        case TransactionCategory.shopping:
          groups['Lifestyle'] = groups['Lifestyle']! + t.amount;
          break;
        default:
          groups['Others'] = groups['Others']! + t.amount;
      }
    }

    final total = groups.values.fold(0.0, (a, b) => a + b);
    final formatter = NumberFormat.compactCurrency(symbol: '\$');

    final colors = [
      AppColors.navy,
      const Color(0xFF4ECDC4),
      const Color(0xFFFFBE0B),
      const Color(0xFFE0E0E0),
    ];

    final sections = groups.entries.toList().asMap().entries.map((entry) {
      final i = entry.key;
      final e = entry.value;
      final pct = total > 0 ? (e.value / total * 100) : 0.0;
      return PieChartSectionData(
        value: pct == 0 ? 0.01 : pct,
        color: colors[i],
        radius: 38,
        showTitle: false,
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Allocation',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'View All',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Donut chart
              SizedBox(
                width: 120,
                height: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      PieChartData(
                        sections: sections,
                        centerSpaceRadius: 36,
                        sectionsSpace: 2,
                        startDegreeOffset: -90,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'TOTAL',
                          style: GoogleFonts.inter(
                            fontSize: 8,
                            color: AppColors.textSecondary,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          formatter.format(total),
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              // Legend
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: groups.entries.toList().asMap().entries.map((e) {
                    final i = e.key;
                    final entry = e.value;
                    final pct = total > 0
                        ? (entry.value / total * 100).toStringAsFixed(0)
                        : '0';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors[i],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              entry.key,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          Text(
                            '$pct%',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Smart Suggestions ---
class _SmartSuggestionsSection extends ConsumerWidget {
  const _SmartSuggestionsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestions = [
      _Suggestion(
        icon: Icons.auto_awesome,
        title: 'Optimize Subscriptions',
        badge: 'HIGH IMPACT',
        badgeColor: const Color(0xFFFFBE0B),
        badgeTextColor: const Color(0xFF7A5800),
        description:
            'You have 3 overlapping streaming services. Consolidating could save you \$34.99/mo.',
        cta: 'Take Action',
      ),
      _Suggestion(
        icon: Icons.swap_horiz,
        title: 'Investment Rebalance',
        badge: 'STRATEGY',
        badgeColor: AppColors.primary.withOpacity(0.15),
        badgeTextColor: AppColors.primary,
        description:
            "Your 'Lifestyle' allocation is exceeding targets. Shift \$200 to your index fund.",
        cta: 'Review Portfolio',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Smart Suggestions',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'View All',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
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

  const _Suggestion({
    required this.icon,
    required this.title,
    required this.badge,
    required this.badgeColor,
    required this.badgeTextColor,
    required this.description,
    required this.cta,
  });
}

class _SuggestionCard extends StatelessWidget {
  final _Suggestion suggestion;
  const _SuggestionCard({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    return Container(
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
                child: Icon(suggestion.icon,
                    color: AppColors.navy, size: 18),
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
              const Icon(Icons.chevron_right,
                  size: 16, color: AppColors.primary),
            ],
          ),
        ],
      ),
    );
  }
}

// --- Smart Allocation Card ---
class _SmartAllocationCard extends ConsumerWidget {
  const _SmartAllocationCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionProvider);
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);

    // Calculate transport savings
    final transportSpent = transactions
        .where((t) =>
            t.isExpense &&
            t.category == TransactionCategory.transport &&
            t.date.isAfter(monthStart))
        .fold(0.0, (sum, t) => sum + t.amount);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          // Circular progress
          SizedBox(
            width: 100,
            height: 100,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 100,
                  height: 100,
                  child: CircularProgressIndicator(
                    value: 0.75,
                    strokeWidth: 6,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF4ECDC4)),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '75%',
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      'GOAL',
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        color: Colors.white54,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Smart Allocation Detected',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "We noticed you've spent 40% less on Transport this month. Would you like to re-allocate \$150 towards your \"Vacation Fund\"?",
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13,
              color: Colors.white60,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.navy,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              child: Text(
                'Allocate Now',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}