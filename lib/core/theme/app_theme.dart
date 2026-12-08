import 'package:flutter/material.dart';

import 'app_dimens.dart';
import 'trading_colors.dart';

/// "Terminal dark" and its light counterpart, both Material 3.
abstract final class AppTheme {
  static final ThemeData dark = _build(
    brightness: Brightness.dark,
    background: const Color(0xFF0E0F12),
    surface: const Color(0xFF16181D),
    onSurface: const Color(0xFFE8E8E8),
    onSurfaceVariant: const Color(0xFF8A8F98),
    primary: const Color(0xFF4C8DFF),
    trading: TradingColors.dark,
  );

  static final ThemeData light = _build(
    brightness: Brightness.light,
    background: const Color(0xFFF7F8FA),
    surface: const Color(0xFFFFFFFF),
    onSurface: const Color(0xFF14161A),
    onSurfaceVariant: const Color(0xFF5F6670),
    primary: const Color(0xFF1F6FEB),
    trading: TradingColors.light,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color onSurface,
    required Color onSurfaceVariant,
    required Color primary,
    required TradingColors trading,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      onPrimary: Colors.white,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      surfaceContainerLowest: background,
      surfaceContainerLow: surface,
      surfaceContainer: surface,
      surfaceContainerHigh: trading.surfaceRaised,
      surfaceContainerHighest: trading.surfaceRaised,
      outlineVariant: trading.divider,
      error: trading.loss,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      extensions: [trading],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, color: onSurface),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: primary.withValues(alpha: 0.16),
        height: 64,
      ),
      dividerTheme: DividerThemeData(color: trading.divider, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius),
          side: BorderSide(color: trading.divider),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
      ),
      dialogTheme: DialogThemeData(backgroundColor: surface, surfaceTintColor: Colors.transparent),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimens.radiusSmall)),
        filled: true,
        fillColor: trading.surfaceRaised,
      ),
      listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: AppDimens.gutter)),
    );
  }
}
