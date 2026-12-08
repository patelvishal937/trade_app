import 'package:intl/intl.dart';

import 'money.dart';

abstract final class MoneyFormat {
  static final NumberFormat _grouped = NumberFormat('#,##,##0', 'en_IN');

  static String rupees(Money value) {
    final sign = value.isNegative ? '−' : '';
    return '$sign₹${_digits(value.paise.abs())}';
  }

  static String amount(Money value) {
    final sign = value.isNegative ? '−' : '';
    return '$sign${_digits(value.paise.abs())}';
  }

  static String signedRupees(Money value) {
    if (value.isZero) return '₹0.00';
    return '${value.isNegative ? '−' : '+'}₹${_digits(value.paise.abs())}';
  }

  static String signedAmount(Money value) {
    if (value.isZero) return '0.00';
    return '${value.isNegative ? '−' : '+'}${_digits(value.paise.abs())}';
  }

  static String signedPercent(int basisPoints) {
    if (basisPoints == 0) return '0.00%';
    final sign = basisPoints.isNegative ? '−' : '+';
    final abs = basisPoints.abs();
    final fraction = (abs % 100).toString().padLeft(2, '0');
    return '$sign${abs ~/ 100}.$fraction%';
  }

  static String quantity(int value) => _grouped.format(value);

  static String _digits(int paise) {
    final rupees = paise ~/ 100;
    final fraction = (paise % 100).toString().padLeft(2, '0');
    return '${_grouped.format(rupees)}.$fraction';
  }
}
