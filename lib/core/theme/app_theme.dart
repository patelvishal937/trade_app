import 'package:flutter/material.dart';

import 'app_dimens.dart';
import 'trading_colors.dart';

abstract final class AppTheme {
  static final ThemeData dark = _build(
    brightness: Brightness.dark,
    background: const Color(0xFF070A0A),
    surface: const Color(0xFF0E1415),
    onSurface: const Color(0xFFF3F5F4),
    onSurfaceVariant: const Color(0xFF8E9796),
    primary: const Color(0xFFF4F6F5),
    trading: TradingColors.dark,
  );

  static final ThemeData light = _build(
    brightness: Brightness.light,
    background: const Color(0xFFF2F4F3),
    surface: const Color(0xFFFFFFFF),
    onSurface: const Color(0xFF0B0F0F),
    onSurfaceVariant: const Color(0xFF6B7372),
    primary: const Color(0xFF0B0F0F),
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
    final scheme = ColorScheme.fromSeed(seedColor: primary, brightness: brightness).copyWith(
      primary: primary,
      onPrimary: brightness == Brightness.dark ? const Color(0xFF070A0A) : Colors.white,
      secondary: trading.gain,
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
        titleTextStyle: TextStyle(fontSize: 28, fontWeight: FontWeight.w500, letterSpacing: -0.8, color: onSurface),
        toolbarHeight: 60,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        indicatorColor: onSurface.withValues(alpha: 0.08),
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radius)),
        height: 64,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected) ? onSurface : onSurfaceVariant.withValues(alpha: 0.8),
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected) ? FontWeight.w600 : FontWeight.w500,
            color: states.contains(WidgetState.selected) ? onSurface : onSurfaceVariant,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: trading.surfaceRaised,
          disabledForegroundColor: onSurfaceVariant,
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radius)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16, letterSpacing: -0.2),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          backgroundColor: trading.surfaceRaised,
          minimumSize: const Size(64, 50),
          side: BorderSide.none,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radius)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, letterSpacing: -0.2),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: onSurface,
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: onSurface)),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radius)),
        side: BorderSide.none,
        backgroundColor: trading.surfaceRaised,
        selectedColor: primary,
        showCheckmark: false,
        labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: onSurface),
        secondaryLabelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: scheme.onPrimary),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radius))),
          side: const WidgetStatePropertyAll(BorderSide.none),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? primary : trading.surfaceRaised,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? scheme.onPrimary : onSurfaceVariant,
          ),
          textStyle: const WidgetStatePropertyAll(TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        ),
      ),
      dividerTheme: DividerThemeData(color: trading.divider, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radiusLarge)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: onSurfaceVariant.withValues(alpha: 0.4),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radiusLarge)),
        titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: onSurface, letterSpacing: -0.3),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: trading.surfaceRaised,
        contentTextStyle: TextStyle(color: onSurface, fontSize: 14),
        actionTextColor: onSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimens.radius)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.dark ? const Color(0xFF040606) : const Color(0xFFE9ECEB),
        hintStyle: TextStyle(color: onSurfaceVariant.withValues(alpha: 0.7)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppDimens.radius), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius),
          borderSide: BorderSide(color: onSurface.withValues(alpha: 0.35)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius),
          borderSide: BorderSide(color: trading.loss.withValues(alpha: 0.6)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius),
          borderSide: BorderSide(color: trading.loss),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(cursorColor: onSurface),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: onSurface),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? scheme.onPrimary : onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? trading.gain : trading.surfaceRaised,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: onSurface,
        thumbColor: onSurface,
        inactiveTrackColor: trading.divider,
      ),
      listTileTheme: const ListTileThemeData(contentPadding: EdgeInsets.symmetric(horizontal: AppDimens.gutter)),
    );
  }
}
