import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../models/category.dart';
import '../../models/transaction.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/export_service.dart';
import '../../shared/widgets/empty_state.dart';
import 'widgets/transaction_filter.dart';
import 'widgets/transaction_tile.dart';

class LedgerScreen extends ConsumerStatefulWidget {
  const LedgerScreen({super.key});

  @override
  ConsumerState<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends ConsumerState<LedgerScreen> {
  final _searchCtrl = TextEditingController();
  TransactionType? _selectedType;
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _exportCsv(List<Transaction> transactions) async {
    try {
      await const ExportService().exportTransactionsCsv(transactions);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Unable to open share sheet on this platform.',
            style: GoogleFonts.inter(color: Colors.white),
          ),
          backgroundColor: AppColors.navy,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final allTransactions = ref.watch(transactionProvider);
    final currencyCode = ref.watch(currencyCodeProvider);

    final filtered = allTransactions.where((t) {
      if (_selectedType != null && t.type != _selectedType) return false;
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return t.title.toLowerCase().contains(q) ||
          t.category.label.toLowerCase().contains(q) ||
          t.note.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.navy),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Recent Ledgers',
          style: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        actions: [
          if (allTransactions.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.ios_share, color: AppColors.navy),
              tooltip: 'Export CSV',
              onPressed: () => _exportCsv(filtered),
            ),
        ],
      ),
      body: allTransactions.isEmpty
          ? EmptyStateWidget(
              icon: Icons.receipt_long,
              title: 'No transactions yet',
              subtitle: 'Start tracking by adding your first transaction',
              actionLabel: 'Add Transaction',
              onAction: () =>
                  Navigator.of(context).pushNamed(AppRoutes.addTransaction),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: TransactionFilterBar(
                    selectedType: _selectedType,
                    onTypeChanged: (type) =>
                        setState(() => _selectedType = type),
                    searchController: _searchCtrl,
                    onSearchChanged: (value) =>
                        setState(() => _query = value.trim()),
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? const EmptyStateWidget(
                          icon: Icons.search_off,
                          title: 'No matching entries',
                          subtitle: 'Try clearing your search or filter.',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 4,
                          ),
                          itemCount: filtered.length + 1,
                          itemBuilder: (context, index) {
                            if (index == filtered.length) {
                              return _buildNewEntryCard(context);
                            }
                            final tx = filtered[index];
                            return TransactionTile(
                              transaction: tx,
                              currencyCode: currencyCode,
                              onDelete: () => ref
                                  .read(transactionProvider.notifier)
                                  .delete(tx.id),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildNewEntryCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 32),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.25),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.lightBlue,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.credit_card,
                color: AppColors.navy,
                size: 26,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'New Entry',
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Record a new Allocation',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.addTransaction),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'Quick Add',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
