import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme.dart';
import '../../../models/transaction.dart';

class TransactionFilterBar extends StatelessWidget {
  final TransactionType? selectedType;
  final ValueChanged<TransactionType?> onTypeChanged;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;

  const TransactionFilterBar({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
    required this.searchController,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: searchController,
          onChanged: onSearchChanged,
          style: GoogleFonts.inter(fontSize: 14, color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search merchant, category, or note...',
            hintStyle: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
            prefixIcon: const Icon(
              Icons.search,
              color: AppColors.textSecondary,
              size: 18,
            ),
            filled: true,
            fillColor: AppColors.card,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _FilterChip(
              label: 'All',
              isSelected: selectedType == null,
              onTap: () => onTypeChanged(null),
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: 'Expenses',
              isSelected: selectedType == TransactionType.expense,
              onTap: () => onTypeChanged(TransactionType.expense),
            ),
            const SizedBox(width: 8),
            _FilterChip(
              label: 'Income',
              isSelected: selectedType == TransactionType.income,
              onTap: () => onTypeChanged(TransactionType.income),
            ),
          ],
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.navy : AppColors.card,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
