import 'package:flutter/material.dart';

abstract final class AppTextStyles {
  static const String monoFamily = 'RobotoMono';

  static const TextStyle price = TextStyle(
    fontFamily: monoFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  static const TextStyle change = TextStyle(fontFamily: monoFamily, fontSize: 12, height: 1.2);

  static const TextStyle figure = TextStyle(fontFamily: monoFamily, fontSize: 14, height: 1.2);

  static const TextStyle figureLarge = TextStyle(
    fontFamily: monoFamily,
    fontSize: 22,
    fontWeight: FontWeight.w500,
    height: 1.15,
  );

  static const TextStyle symbol = TextStyle(fontSize: 16, fontWeight: FontWeight.w500, height: 1.2);

  static const TextStyle caption = TextStyle(fontSize: 12, height: 1.2);
}
