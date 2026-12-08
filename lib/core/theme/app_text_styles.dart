import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static const TextStyle price = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.2,
    fontFeatures: _tabular,
  );

  static const TextStyle change = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.2,
    fontFeatures: _tabular,
  );

  static const TextStyle figure = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.2,
    fontFeatures: _tabular,
  );

  static const TextStyle figureLarge = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    height: 1.15,
    letterSpacing: -0.4,
    fontFeatures: _tabular,
  );

  static const TextStyle display = TextStyle(
    fontSize: 38,
    fontWeight: FontWeight.w500,
    height: 1.05,
    letterSpacing: -1.2,
    fontFeatures: _tabular,
  );

  static const TextStyle symbol = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: -0.2,
  );

  static const TextStyle caption = TextStyle(fontSize: 13, height: 1.2);

  static const TextStyle overline = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.1,
    height: 1.2,
  );
}
