import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../app/theme.dart';
import '../../../providers/transaction_provider.dart';

class SpendingVelocityBarChart extends ConsumerWidget {
  /// 0 = Daily (7 days), 1 = Weekly (4 weeks), 2 = Monthly (6 months)
  final int periodMode;

  const SpendingVelocityBarChart({super.key, this.periodMode = 0});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionProvider);
    final now = DateTime.now();

    late final List<String> labels;
    late final List<double> buckets;
    late final String subtitle;

    if (periodMode == 1) {
      subtitle = 'Last 4 weeks';
      labels = ['W1', 'W2', 'W3', 'W4'];
      buckets = List.generate(4, (i) {
        final start = now.subtract(Duration(days: (4 - i) * 7));
        final end = start.add(const Duration(days: 7));
        return transactions
            .where((t) =>
                t.isExpense && !t.date.isBefore(start) && t.date.isBefore(end))
            .fold(0.0, (sum, t) => sum + t.amount);
      });
    } else if (periodMode == 2) {
      subtitle = 'Last 6 months';
      labels = List.generate(6, (i) {
        final dt = DateTime(now.year, now.month - (5 - i), 1);
        return DateFormat('MMM').format(dt).toUpperCase();
      });
      buckets = List.generate(6, (i) {
        final dt = DateTime(now.year, now.month - (5 - i), 1);
        return transactions
            .where((t) =>
                t.isExpense &&
                t.date.year == dt.year &&
                t.date.month == dt.month)
            .fold(0.0, (sum, t) => sum + t.amount);
      });
    } else {
      subtitle = 'This week (Mon - Sun)';
      labels = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
      final monday = now.subtract(Duration(days: now.weekday - 1));
      buckets = List.generate(7, (i) {
        final day = monday.add(Duration(days: i));
        return transactions
            .where((t) =>
                t.isExpense &&
                t.date.year == day.year &&
                t.date.month == day.month &&
                t.date.day == day.day)
            .fold(0.0, (sum, t) => sum + t.amount);
      });
    }

    final maxSpend =
        buckets.reduce((a, b) => a > b ? a : b).clamp(1.0, double.infinity);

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
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.badge.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.show_chart,
                      size: 12,
                      color: AppColors.badge,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'LIVE',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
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
            height: 135,
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= labels.length) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            labels[i],
                            style: GoogleFonts.inter(
                              fontSize: 9,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(
                  buckets.length,
                  (i) => BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: buckets[i] == 0 ? maxSpend * 0.08 : buckets[i],
                        color: buckets[i] >= maxSpend * 0.8 && buckets[i] > 0
                            ? AppColors.navy
                            : AppColors.navy.withValues(alpha: 0.3),
                        width: 18,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6),
                        ),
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
