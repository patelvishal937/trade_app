/// Shared sizes and durations, so widgets carry no magic numbers.
abstract final class AppDimens {
  /// Comfortable density: symbol + company name on two lines.
  static const double rowHeight = 64;
  static const double gutter = 16;
  static const double gap = 8;
  static const double gapSmall = 4;
  static const double radius = 12;
  static const double radiusSmall = 8;

  static const Duration flash = Duration(milliseconds: 400);
}
