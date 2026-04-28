import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../app/theme.dart';
import '../../models/category.dart';
import '../../models/budget.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/budget_provider.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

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
            const _MonthlyBurnCard(),
            const SizedBox(height: 24),
            const _SpendingVelocityChart(),
            const SizedBox(height: 16),
            const _BudgetRemainingPill(),
            const SizedBox(height: 28),
            const _CategoryChipsRow(),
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

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.card,
      elevation: 0,
      leading: Padding(
        padding: const EdgeInsets.all(10),
        child: CircleAvatar(
          backgroundColor: AppColors.navy,
          child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 16),
        ),
      ),
      title: Text('Sovereign Ledger',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.navy)),
      actions: [
        IconButton(icon: const Icon(Icons.notifications_none, color: AppColors.navy), onPressed: () {}),
      ],
    );
  }

  void _showAddBudget(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddBudgetSheet(),
    );
  }
}

// ── Monthly Burn Card ─────────────────────────────────────────
class _MonthlyBurnCard extends ConsumerWidget {
  const _MonthlyBurnCard();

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

    final progress = totalLimit > 0 ? (totalSpent / totalLimit).clamp(0.0, 1.0) : 0.0;
    final left = totalLimit - totalSpent;
    final percent = (progress * 100).toStringAsFixed(0);
    final isOnTrack = progress < 0.8;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('MONTHLY BURN',
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white60, letterSpacing: 1.2)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isOnTrack ? AppColors.badge.withOpacity(0.2) : AppColors.expense.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isOnTrack ? AppColors.badge.withOpacity(0.6) : AppColors.expense.withOpacity(0.6)),
                ),
                child: Text(isOnTrack ? 'ON TRACK' : 'OVER BUDGET',
                    style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isOnTrack ? AppColors.badge : AppColors.expense,
                        letterSpacing: 0.5)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(formatter.format(totalSpent),
              style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.white.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(isOnTrack ? const Color(0xFF7EB8F7) : AppColors.expense),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$percent% of ${formatter.format(totalLimit)} limit',
                  style: GoogleFonts.inter(fontSize: 11, color: Colors.white54)),
              Text('${formatter.format(left.abs())} ${left < 0 ? 'over' : 'left'}',
                  style: GoogleFonts.inter(fontSize: 11, color: Colors.white54)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Spending Velocity Chart ───────────────────────────────────
class _SpendingVelocityChart extends ConsumerWidget {
  const _SpendingVelocityChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionProvider);
    final now = DateTime.now();
    final weekday = now.weekday;
    final monday = now.subtract(Duration(days: weekday - 1));

    final dailySpend = List.generate(7, (i) {
      final day = monday.add(Duration(days: i));
      return transactions
          .where((t) => t.isExpense && t.date.year == day.year && t.date.month == day.month && t.date.day == day.day)
          .fold(0.0, (sum, t) => sum + t.amount);
    });

    final maxSpend = dailySpend.reduce((a, b) => a > b ? a : b).clamp(1.0, double.infinity);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Spending Velocity',
                      style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  Text('Trend relative to baseline',
                      style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.badge.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  children: [
                    const Icon(Icons.arrow_downward, size: 12, color: AppColors.badge),
                    const SizedBox(width: 2),
                    Text('12.4%',
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.badge)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            child: BarChart(BarChartData(
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
                      final i = value.toInt();
                      if (i < 0 || i >= days.length) return const SizedBox();
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(days[i], style: GoogleFonts.inter(fontSize: 9, color: AppColors.textSecondary)),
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
                      toY: dailySpend[i] == 0 ? maxSpend * 0.1 : dailySpend[i],
                      color: dailySpend[i] >= maxSpend * 0.8 ? AppColors.navy : AppColors.navy.withOpacity(0.3),
                      width: 20,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                    ),
                  ],
                ),
              ),
              maxY: maxSpend * 1.2,
            )),
          ),
        ],
      ),
    );
  }
}

// ── Budget Remaining Pill ─────────────────────────────────────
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
    final remaining = (totalLimit - totalSpent).clamp(0.0, double.infinity);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
                child: const Icon(Icons.account_balance_wallet_outlined, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 12),
              Text('Budget Remaining',
                  style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            ],
          ),
          Text(formatter.format(remaining),
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.navy)),
        ],
      ),
    );
  }
}

// ── Category Chips Row ────────────────────────────────────────
class _CategoryChipsRow extends StatefulWidget {
  const _CategoryChipsRow();

  @override
  State<_CategoryChipsRow> createState() => _CategoryChipsRowState();
}

class _CategoryChipsRowState extends State<_CategoryChipsRow> {
  int _selected = 0;

  final List<TransactionCategory> _chips = [
    TransactionCategory.food,
    TransactionCategory.transport,
    TransactionCategory.salary,
    TransactionCategory.shopping,
    TransactionCategory.entertainment,
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _chips.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          if (index == _chips.length) return _newChip();
          final cat = _chips[index];
          final isSelected = _selected == index;
          return GestureDetector(
            onTap: () => setState(() => _selected = index),
            child: Container(
              width: 68,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.navy : AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isSelected ? AppColors.navy : Colors.grey.shade200),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(cat.icon, size: 20, color: isSelected ? Colors.white : cat.color),
                  const SizedBox(height: 4),
                  Text(cat.label,
                      style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : AppColors.textSecondary)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _newChip() {
    return Container(
      width: 68,
      decoration: BoxDecoration(
          color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: Colors.grey.shade200)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.add, size: 20, color: AppColors.textSecondary),
          const SizedBox(height: 4),
          Text('New', style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

// ── Add Category Button ───────────────────────────────────────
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
        label: Text('Add New Category', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600)),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

// ── Categories List ───────────────────────────────────────────
class _CategoriesList extends ConsumerWidget {
  const _CategoriesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgets = ref.watch(budgetProvider);
    final transactions = ref.watch(transactionProvider);
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Categories',
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            TextButton(
              onPressed: () {},
              child: Text('VIEW ALL',
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary, letterSpacing: 0.5)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (budgets.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
            child: Center(
              child: Text('No budgets set yet.\nTap "Add New Category" to get started.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(color: AppColors.textSecondary, fontSize: 13)),
            ),
          )
        else
          ...budgets.map((budget) {
            final cat = TransactionCategory.values[budget.categoryIndex];
            final spent = transactions
                .where((t) => t.isExpense && t.categoryIndex == budget.categoryIndex && t.date.isAfter(monthStart))
                .fold(0.0, (sum, t) => sum + t.amount);
            final left = budget.limitAmount - spent;
            final progress = (spent / budget.limitAmount).clamp(0.0, 1.0);
            final isOver = left < 0;

            return _CategoryBudgetCard(
              category: cat,
              spent: spent,
              left: left,
              progress: progress,
              isOver: isOver,
              formatter: formatter,
              onDelete: () => ref.read(budgetProvider.notifier).delete(budget.id),
            );
          }),
      ],
    );
  }
}

class _CategoryBudgetCard extends StatelessWidget {
  final TransactionCategory category;
  final double spent;
  final double left;
  final double progress;
  final bool isOver;
  final NumberFormat formatter;
  final VoidCallback onDelete;

  const _CategoryBudgetCard({
    required this.category,
    required this.spent,
    required this.left,
    required this.progress,
    required this.isOver,
    required this.formatter,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(category.icon, color: category.color, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(category.label,
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              ),
              GestureDetector(
                onTap: onDelete,
                child: const Icon(Icons.delete_outline, size: 18, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(isOver ? AppColors.expense : AppColors.primary),
              minHeight: 5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatter.format(spent),
                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              Text(
                '${formatter.format(left.abs())} ${isOver ? 'OVER' : 'LEFT'}',
                style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isOver ? AppColors.expense : AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Add Budget Sheet ──────────────────────────────────────────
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
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Text('Set Budget',
              style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          const SizedBox(height: 20),
          Text('Category',
              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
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
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.navy : AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(cat.icon, size: 16, color: isSelected ? Colors.white : cat.color),
                        const SizedBox(width: 6),
                        Text(cat.label,
                            style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : AppColors.textPrimary)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          Text('Budget Limit',
              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              hintText: '0.00',
              prefixText: '\$ ',
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 16),
          Text('Period',
              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Row(
            children: ['weekly', 'monthly'].map((p) {
              final isSelected = _period == p;
              return GestureDetector(
                onTap: () => setState(() => _period = p),
                child: Container(
                  margin: const EdgeInsets.only(right: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.navy : AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(p[0].toUpperCase() + p.substring(1),
                      style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? Colors.white : AppColors.textPrimary)),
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
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: Text('Save Budget',
                  style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    final amount = double.tryParse(_amountController.text);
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