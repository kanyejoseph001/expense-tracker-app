import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../models/category.dart';
import '../../../models/transaction.dart';

class TransactionTile extends StatelessWidget {
  final Transaction transaction;
  final String currencyCode;
  final VoidCallback? onDelete;
  final bool asCard;

  const TransactionTile({
    super.key,
    required this.transaction,
    this.currencyCode = 'USD',
    this.onDelete,
    this.asCard = true,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      margin: asCard ? const EdgeInsets.symmetric(vertical: 4) : EdgeInsets.zero,
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: asCard ? 14 : 12,
      ),
      decoration: asCard
          ? BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
            )
          : null,
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: transaction.category.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              transaction.category.icon,
              color: transaction.category.color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${transaction.category.label.toUpperCase()} • ${DateFormatter.time(transaction.date)}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${transaction.isExpense ? '-' : '+'}${CurrencyFormatter.format(transaction.amount, currencyCode: currencyCode)}',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: transaction.isExpense
                      ? AppColors.expense
                      : AppColors.income,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                DateFormatter.shortDate(transaction.date).toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    if (onDelete == null) return content;

    return Dismissible(
      key: Key(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.expense,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 22),
      ),
      onDismissed: (_) => onDelete!(),
      child: content,
    );
  }
}
