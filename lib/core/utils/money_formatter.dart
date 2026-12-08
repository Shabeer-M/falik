import 'package:falik/core/config/currency_config.dart';
import 'package:intl/intl.dart';

final NumberFormat _format = NumberFormat.currency(
  locale: CurrencyConfig.locale,
  name: CurrencyConfig.code,
  symbol: CurrencyConfig.symbol,
  decimalDigits: CurrencyConfig.decimalDigits,
);

/// 124900 -> AED 1,249.00
String formatMoney(int minorUnits) =>
    _format.format(minorUnits / CurrencyConfig.minorUnitsPerMajor);
