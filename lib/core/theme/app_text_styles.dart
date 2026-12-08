import 'package:flutter/material.dart';

/// Number styles use Roboto Mono, a fixed-width face, so a ticking price
/// never shifts sideways. Labels use the platform font.
abstract final class AppTextStyles {
  static const String monoFamily = 'RobotoMono';

  /// Last traded price in a row.
  static const TextStyle price = TextStyle(
    fontFamily: monoFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  /// Change and change % under a price.
  static const TextStyle change = TextStyle(
    fontFamily: monoFamily,
    fontSize: 12,
    height: 1.2,
  );

  /// Values in tables such as quantity or average cost.
  static const TextStyle figure = TextStyle(
    fontFamily: monoFamily,
    fontSize: 14,
    height: 1.2,
  );

  /// Large totals such as the portfolio value.
  static const TextStyle figureLarge = TextStyle(
    fontFamily: monoFamily,
    fontSize: 22,
    fontWeight: FontWeight.w500,
    height: 1.15,
  );

  /// Stock symbol in a row.
  static const TextStyle symbol = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  /// Company name under a symbol.
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    height: 1.2,
  );
}
