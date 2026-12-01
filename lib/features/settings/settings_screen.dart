import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/config/app_config.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/budget_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../services/export_service.dart';
import '../../services/hive_service.dart';
import '../../shared/widgets/app_bar.dart';
import '../../shared/widgets/confirmation_dialog.dart';
import 'widgets/currency_selector.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const SovereignAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildProfileCard(context, settings),
            const SizedBox(height: 16),
            _buildLedgerCards(context),
            const SizedBox(height: 28),
            _buildSectionLabel('SECURITY & ACCESS'),
            const SizedBox(height: 10),
            _buildSecuritySection(context, ref, settings.biometricsEnabled),
            const SizedBox(height: 28),
            _buildSectionLabel('PREFERENCES & DATA'),
            const SizedBox(height: 10),
            _buildPreferencesSection(context, ref, settings),
            const SizedBox(height: 24),
            _buildSignOutButton(context),
            const SizedBox(height: 24),
            _buildFooter(),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context, AppSettings settings) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.navy.withValues(alpha: 0.1),
                child: const Icon(
                  Icons.person,
                  color: AppColors.navy,
                  size: 28,
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: AppColors.badge,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 10),
                ),
              ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  settings.userName,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.navy.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    settings.membershipTier,
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLedgerCards(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => Navigator.of(context).pushNamed(AppRoutes.ledger),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.account_balance_wallet_outlined,
                    color: AppColors.navy,
                    size: 24,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Default Ledger',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.defaultLedgerName,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.navy,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 24,
                ),
                const SizedBox(height: 12),
                Text(
                  AppConfig.useDemoData ? 'Demo Mode Active' : 'Live Sync',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Executive',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
        letterSpacing: 1.4,
      ),
    );
  }

  Widget _buildSecuritySection(
    BuildContext context,
    WidgetRef ref,
    bool biometrics,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.fingerprint,
                    color: AppColors.navy,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Biometrics',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        biometrics
                            ? 'FaceID or TouchID Enabled'
                            : 'Biometric prompt disabled',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: biometrics,
                  onChanged: (val) =>
                      ref.read(settingsProvider.notifier).setBiometrics(val),
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.badge,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade100, indent: 16),
          InkWell(
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.changePassword),
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.password,
                      color: AppColors.navy,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'User Password',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Update security credentials',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right,
                    color: AppColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferencesSection(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) {
    final currencyOption = CurrencyFormatter.optionFor(settings.currencyCode);
    final items = [
      _PrefItem(
        icon: Icons.currency_exchange,
        title: 'Currency',
        subtitle: currencyOption.displayLabel,
        hasChevron: true,
        onTap: () => CurrencySelectorSheet.show(context),
      ),
      _PrefItem(
        icon: Icons.ios_share,
        title: 'Export Ledger (CSV)',
        subtitle: 'Download or share all transactions',
        hasChevron: true,
        onTap: () => _exportCsv(context, ref),
      ),
      if (AppConfig.useDemoData)
        _PrefItem(
          icon: Icons.restart_alt,
          title: 'Reset Demo Data',
          subtitle: 'Restore sample transactions & budgets',
          hasChevron: false,
          onTap: () => _resetDemoData(context, ref),
        ),
      _PrefItem(
        icon: Icons.language,
        title: 'Language',
        subtitle: settings.language,
        hasChevron: false,
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'English (US) is currently active.',
                style: GoogleFonts.inter(color: Colors.white),
              ),
              backgroundColor: AppColors.navy,
            ),
          );
        },
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          final isLast = i == items.length - 1;

          return Column(
            children: [
              InkWell(
                onTap: item.onTap,
                borderRadius: BorderRadius.vertical(
                  top: i == 0 ? const Radius.circular(16) : Radius.zero,
                  bottom: isLast ? const Radius.circular(16) : Radius.zero,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(item.icon, color: AppColors.navy, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              item.subtitle,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (item.hasChevron)
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.textSecondary,
                        ),
                    ],
                  ),
                ),
              ),
              if (!isLast)
                Divider(height: 1, color: Colors.grey.shade100, indent: 16),
            ],
          );
        }).toList(),
      ),
    );
  }

  Future<void> _exportCsv(BuildContext context, WidgetRef ref) async {
    final transactions = ref.read(transactionProvider);
    try {
      await const ExportService().exportTransactionsCsv(transactions);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Export prepared (${transactions.length} rows).',
            style: GoogleFonts.inter(color: Colors.white),
          ),
          backgroundColor: AppColors.navy,
        ),
      );
    }
  }

  Future<void> _resetDemoData(BuildContext context, WidgetRef ref) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Reset Demo Data',
      message:
          'Restore the default sample transactions and monthly budgets?',
      confirmLabel: 'Reset',
      confirmColor: AppColors.navy,
    );
    if (!confirmed) return;

    await HiveService.resetDemoData();
    ref.read(transactionProvider.notifier).reload();
    ref.read(budgetProvider.notifier).reload();

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Demo data restored!',
          style: GoogleFonts.inter(color: Colors.white),
        ),
        backgroundColor: AppColors.badge,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildSignOutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: () => _confirmSignOut(context),
        icon: const Icon(Icons.logout, size: 18),
        label: Text(
          'Sign Out',
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFFFEEEE),
          foregroundColor: AppColors.expense,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out?',
      confirmLabel: 'Sign Out',
    );
    if (!confirmed || !context.mounted) return;

    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.liveness, (_) => false);
  }

  Widget _buildFooter() {
    return Center(
      child: Text(
        'SOVEREIGN LEDGER V${AppConfig.appVersion}',
        style: GoogleFonts.inter(
          fontSize: 11,
          color: AppColors.textSecondary,
          letterSpacing: 1,
        ),
      ),
    );
  }
}

class _PrefItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool hasChevron;
  final VoidCallback onTap;

  const _PrefItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.hasChevron,
    required this.onTap,
  });
}
