import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../app/theme.dart';
import '../../models/transaction.dart';
import '../../models/category.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/transaction_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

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
            const _BalanceCard(),
            const SizedBox(height: 24),
            const _AllocationsSection(),
            const SizedBox(height: 24),
            const _SpendingTrendSection(),
            const SizedBox(height: 24),
            const _RecentLedgerSection(),
            const SizedBox(height: 100),
          ],
        ),
      ),
      floatingActionButton: const _QuickActionFab(),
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
      title: Text(
        'Sovereign Ledger',
        style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.navy),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none, color: AppColors.navy),
          onPressed: () {},
        ),
      ],
    );
  }
}

// ── Balance Card ─────────────────────────────────────────────
class _BalanceCard extends ConsumerWidget {
  const _BalanceCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balance = ref.watch(balanceProvider);
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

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
              Text('LIQUID WEALTH PORTFOLIO',
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white60, letterSpacing: 1.2)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.badge.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.badge.withOpacity(0.5)),
                ),
                child: Text('+12.5%',
                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.badge)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(formatter.format(balance.abs()),
              style: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 4),
          Text('Market valuation as of today',
              style: GoogleFonts.inter(fontSize: 12, color: Colors.white54)),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _CardButton(label: 'DEPOSIT', onTap: () {})),
              const SizedBox(width: 12),
              Expanded(child: _CardButton(label: 'WITHDRAW', onTap: () {})),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _CardButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Center(
          child: Text(label,
              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.8)),
        ),
      ),
    );
  }
}

// ── Allocations ───────────────────────────────────────────────
class _AllocationsSection extends ConsumerWidget {
  const _AllocationsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionProvider);

    final Map<TransactionCategory, double> spending = {};
    final Map<TransactionCategory, double> budgets = {
      TransactionCategory.transport: 360,
      TransactionCategory.dining: 500,
      TransactionCategory.shopping: 400,
      TransactionCategory.technology: 200,
    };

    for (final t in transactions.where((t) => t.isExpense)) {
      spending[t.category] = (spending[t.category] ?? 0) + t.amount;
    }

    final categories = budgets.keys.toList();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Allocations',
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            TextButton(
              onPressed: () {},
              child: Text('View All',
                  style: GoogleFonts.inter(fontSize: 13, color: AppColors.primary, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 130,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final cat = categories[index];
              final spent = spending[cat] ?? 0;
              final budget = budgets[cat]!;
              final left = budget - spent;
              final progress = (spent / budget).clamp(0.0, 1.0);
              return _AllocationCard(category: cat, spent: spent, left: left, progress: progress);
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

  const _AllocationCard({
    required this.category,
    required this.spent,
    required this.left,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    final isOverBudget = left < 0;

    return Container(
      width: 140,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(category.icon, color: category.color, size: 22),
          const SizedBox(height: 8),
          Text(category.label,
              style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(formatter.format(spent),
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.expense),
              minHeight: 4,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${formatter.format(left.abs())} ${isOverBudget ? 'OVER' : 'LEFT'}',
            style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isOverBudget ? AppColors.expense : AppColors.textSecondary,
                letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }
}

// ── Spending Trend ────────────────────────────────────────────
class _SpendingTrendSection extends ConsumerWidget {
  const _SpendingTrendSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionProvider);
    final now = DateTime.now();

    final weeklySpend = List.generate(4, (i) {
      final weekStart = now.subtract(Duration(days: (3 - i) * 7));
      final weekEnd = weekStart.add(const Duration(days: 7));
      return transactions
          .where((t) => t.isExpense && t.date.isAfter(weekStart) && t.date.isBefore(weekEnd))
          .fold(0.0, (sum, t) => sum + t.amount);
    });

    final spots = weeklySpend.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList();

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
                  Text('Spending Trend',
                      style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  Text('Oct 1 - Oct 15, 2023',
                      style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
                ],
              ),
              Row(
                children: [
                  _dot(AppColors.navy),
                  const SizedBox(width: 4),
                  _dot(Colors.grey.shade300),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            child: LineChart(LineChartData(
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
                      final labels = ['W1', 'W2', 'W3', 'W4'];
                      final index = value.toInt();
                      if (index < 0 || index >= labels.length) return const SizedBox();
                      return Text(labels[index],
                          style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary));
                    },
                  ),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots.every((s) => s.y == 0)
                      ? [const FlSpot(0, 100), const FlSpot(1, 300), const FlSpot(2, 200), const FlSpot(3, 500)]
                      : spots,
                  isCurved: true,
                  color: AppColors.navy,
                  barWidth: 2.5,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, _, __, ___) =>
                        FlDotCirclePainter(radius: 4, color: AppColors.navy, strokeWidth: 2, strokeColor: Colors.white),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [AppColors.navy.withOpacity(0.15), AppColors.navy.withOpacity(0.0)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            )),
          ),
        ],
      ),
    );
  }

  Widget _dot(Color color) =>
      Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: color));
}

// ── Recent Ledger ─────────────────────────────────────────────
class _RecentLedgerSection extends ConsumerWidget {
  const _RecentLedgerSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentTransactionsProvider);
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recent Ledger',
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            TextButton(
              onPressed: () => Navigator.of(context).pushNamed('/ledger'),
              child: Text('VIEW ALL',
                  style: GoogleFonts.inter(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
          child: recent.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                      child: Text('No transactions yet',
                          style: GoogleFonts.inter(color: AppColors.textSecondary))),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recent.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: Colors.grey.shade100, indent: 60),
                  itemBuilder: (context, index) =>
                      _TransactionTile(transaction: recent[index], formatter: formatter),
                ),
        ),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final NumberFormat formatter;
  const _TransactionTile({required this.transaction, required this.formatter});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d');
    final timeFormat = DateFormat('h:mm a');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: transaction.category.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(transaction.category.icon, color: transaction.category.color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(transaction.title,
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 2),
                Text(
                  '${transaction.category.label.toUpperCase()} • ${timeFormat.format(transaction.date)}',
                  style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary, letterSpacing: 0.3),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${transaction.isExpense ? '-' : '+'}${formatter.format(transaction.amount)}',
                style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: transaction.isExpense ? AppColors.expense : AppColors.income),
              ),
              const SizedBox(height: 2),
              Text(dateFormat.format(transaction.date).toUpperCase(),
                  style: GoogleFonts.inter(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Quick Action FAB ──────────────────────────────────────────
class _QuickActionFab extends StatefulWidget {
  const _QuickActionFab();

  @override
  State<_QuickActionFab> createState() => _QuickActionFabState();
}

class _QuickActionFabState extends State<_QuickActionFab> with SingleTickerProviderStateMixin {
  bool _isOpen = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnim;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
    _scaleAnim = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  void _toggle() {
    setState(() => _isOpen = !_isOpen);
    _isOpen ? _controller.forward() : _controller.reverse();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_isOpen)
          FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              alignment: Alignment.bottomRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A3A5C),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 16, offset: const Offset(0, 6))],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _actionBtn(Icons.edit_outlined, () {
                      _toggle();
                      Navigator.of(context).pushNamed('/add-transaction');
                    }),
                    const SizedBox(width: 8),
                    _actionBtn(Icons.qr_code_scanner, () {
                      _toggle();
                      Navigator.of(context).pushNamed('/add-transaction');
                    }),
                    const SizedBox(width: 8),
                    _actionBtn(Icons.upload_file_outlined, () {
                      _toggle();
                      Navigator.of(context).pushNamed('/add-transaction');
                    }),
                    const SizedBox(width: 8),
                    _actionBtn(Icons.close, _toggle, isActive: true),
                  ],
                ),
              ),
            ),
          ),
        if (_isOpen) const SizedBox(height: 12),
        FloatingActionButton(
          onPressed: _toggle,
          backgroundColor: AppColors.navy,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: AnimatedRotation(
            turns: _isOpen ? 0.125 : 0,
            duration: const Duration(milliseconds: 250),
            child: Icon(_isOpen ? Icons.close : Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _actionBtn(IconData icon, VoidCallback onTap, {bool isActive = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isActive ? AppColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: isActive ? Colors.white : AppColors.navy, size: 20),
      ),
    );
  }
}