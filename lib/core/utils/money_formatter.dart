import 'package:intl/intl.dart';

final NumberFormat _rupees = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 0,
);

/// 2499 -> ₹2,499
String formatMoney(int rupees) => _rupees.format(rupees);
