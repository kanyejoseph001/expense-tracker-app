import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../app/theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../providers/settings_provider.dart';

class CurrencySelectorSheet extends ConsumerWidget {
  const CurrencySelectorSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const CurrencySelectorSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentCode = ref.watch(currencyCodeProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Select Currency',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            ...CurrencyFormatter.supportedCurrencies.map((option) {
              final isSelected = option.code == currentCode;
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: CircleAvatar(
                  backgroundColor:
                      isSelected ? AppColors.navy : AppColors.background,
                  child: Text(
                    option.symbol,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      color: isSelected ? Colors.white : AppColors.navy,
                    ),
                  ),
                ),
                title: Text(
                  '${option.code} — ${option.name}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(Icons.check_circle, color: AppColors.badge)
                    : null,
                onTap: () async {
                  await ref
                      .read(settingsProvider.notifier)
                      .setCurrency(option.code);
                  if (context.mounted) Navigator.of(context).pop();
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
