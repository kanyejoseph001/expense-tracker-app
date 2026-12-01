import '../utils/currency_formatter.dart';

extension DoubleExtensions on double {
  String toCurrency({
    String currencyCode = 'USD',
    int decimalDigits = 2,
  }) {
    return CurrencyFormatter.format(
      this,
      currencyCode: currencyCode,
      decimalDigits: decimalDigits,
    );
  }

  String toCompactCurrency({String currencyCode = 'USD'}) {
    return CurrencyFormatter.formatCompact(
      this,
      currencyCode: currencyCode,
    );
  }

  String toPercentString({int fractionDigits = 0}) {
    return '${toStringAsFixed(fractionDigits)}%';
  }
}
