import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../models/category.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../shared/layouts/main_layout.dart';

class AllocationDonutCard extends ConsumerWidget {
  const AllocationDonutCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionProvider);
    final currencyCode = ref.watch(currencyCodeProvider);

    final Map<String, double> groups = {
      'Food & Health': 0,
      'Tech & Wealth': 0,
      'Lifestyle': 0,
      'Transport & Other': 0,
    };

    for (final t in transactions.where((t) => t.isExpense)) {
      switch (t.category) {
        case TransactionCategory.food:
        case TransactionCategory.health:
          groups['Food & Health'] = groups['Food & Health']! + t.amount;
          break;
        case TransactionCategory.investment:
        case TransactionCategory.technology:
          groups['Tech & Wealth'] = groups['Tech & Wealth']! + t.amount;
          break;
        case TransactionCategory.dining:
        case TransactionCategory.entertainment:
        case TransactionCategory.shopping:
          groups['Lifestyle'] = groups['Lifestyle']! + t.amount;
          break;
        default:
          groups['Transport & Other'] =
              groups['Transport & Other']! + t.amount;
      }
    }

    final total = groups.values.fold(0.0, (a, b) => a + b);
    const colors = [
      AppColors.navy,
      AppColors.tealAccent,
      AppColors.amberAccent,
      Color(0xFFE0E0E0),
    ];

    final entries = groups.entries.toList();
    final sections = entries.asMap().entries.map((entry) {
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
                onPressed: () =>
                    ref.read(bottomNavProvider.notifier).state = 1,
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
                          CurrencyFormatter.formatCompact(
                            total,
                            currencyCode: currencyCode,
                          ),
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: entries.asMap().entries.map((e) {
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
