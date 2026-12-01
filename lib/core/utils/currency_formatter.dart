import 'package:intl/intl.dart';

class CurrencyOption {
  final String code;
  final String symbol;
  final String name;

  const CurrencyOption({
    required this.code,
    required this.symbol,
    required this.name,
  });

  String get displayLabel => '$code ($symbol)';
}

class CurrencyFormatter {
  const CurrencyFormatter._();

  static const List<CurrencyOption> supportedCurrencies = [
    CurrencyOption(code: 'USD', symbol: '\$', name: 'US Dollar'),
    CurrencyOption(code: 'EUR', symbol: '€', name: 'Euro'),
    CurrencyOption(code: 'GBP', symbol: '£', name: 'British Pound'),
    CurrencyOption(code: 'CAD', symbol: 'C\$', name: 'Canadian Dollar'),
    CurrencyOption(code: 'NGN', symbol: '₦', name: 'Nigerian Naira'),
  ];

  static String symbolFor(String currencyCode) {
    final match = supportedCurrencies.where((c) => c.code == currencyCode);
    return match.isNotEmpty ? match.first.symbol : '\$';
  }

  static CurrencyOption optionFor(String currencyCode) {
    return supportedCurrencies.firstWhere(
      (c) => c.code == currencyCode,
      orElse: () => supportedCurrencies.first,
    );
  }

  static NumberFormat numberFormat({
    String currencyCode = 'USD',
    int decimalDigits = 2,
  }) {
    return NumberFormat.currency(
      symbol: symbolFor(currencyCode),
      decimalDigits: decimalDigits,
    );
  }

  static String format(
    double amount, {
    String currencyCode = 'USD',
    int decimalDigits = 2,
  }) {
    return numberFormat(
      currencyCode: currencyCode,
      decimalDigits: decimalDigits,
    ).format(amount);
  }

  static String formatCompact(
    double amount, {
    String currencyCode = 'USD',
  }) {
    return NumberFormat.compactCurrency(
      symbol: symbolFor(currencyCode),
    ).format(amount);
  }
}
