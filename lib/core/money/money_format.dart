import 'package:intl/intl.dart';

import 'money.dart';

/// Formats money and percentages for display in Indian notation.
///
/// [NumberFormat] instances are expensive to build, so they are created once
/// and reused; formatting happens on every price tick.
abstract final class MoneyFormat {
  static final NumberFormat _grouped = NumberFormat('#,##,##0', 'en_IN');

  /// `₹12,34,567.85`, or `-₹3.05` for negative amounts.
  static String rupees(Money value) {
    final sign = value.isNegative ? '−' : '';
    return '$sign₹${_digits(value.paise.abs())}';
  }

  /// `12,34,567.85` without the currency symbol, for dense price columns.
  static String amount(Money value) {
    final sign = value.isNegative ? '−' : '';
    return '$sign${_digits(value.paise.abs())}';
  }

  /// `+₹12.40`, `−₹3.05` or `₹0.00`.
  static String signedRupees(Money value) {
    if (value.isZero) return '₹0.00';
    return '${value.isNegative ? '−' : '+'}₹${_digits(value.paise.abs())}';
  }

  /// `+12.40`, `−3.05` or `0.00`, for change columns.
  static String signedAmount(Money value) {
    if (value.isZero) return '0.00';
    return '${value.isNegative ? '−' : '+'}${_digits(value.paise.abs())}';
  }

  /// Basis points as a signed percentage: 42 → `+0.42%`, −125 → `−1.25%`.
  static String signedPercent(int basisPoints) {
    if (basisPoints == 0) return '0.00%';
    final sign = basisPoints.isNegative ? '−' : '+';
    final abs = basisPoints.abs();
    final fraction = (abs % 100).toString().padLeft(2, '0');
    return '$sign${abs ~/ 100}.$fraction%';
  }

  /// Whole number with Indian grouping: 1500000 → `15,00,000`.
  static String quantity(int value) => _grouped.format(value);

  static String _digits(int paise) {
    final rupees = paise ~/ 100;
    final fraction = (paise % 100).toString().padLeft(2, '0');
    return '${_grouped.format(rupees)}.$fraction';
  }
}
