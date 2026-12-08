import 'package:flutter/material.dart';

/// Market-specific colours that Material's [ColorScheme] has no slot for.
///
/// Widgets read these through `context.tradingColors` and never hard-code
/// green or red, so both themes stay consistent.
@immutable
class TradingColors extends ThemeExtension<TradingColors> {
  const TradingColors({
    required this.gain,
    required this.loss,
    required this.neutral,
    required this.gainFlash,
    required this.lossFlash,
    required this.surfaceRaised,
    required this.divider,
  });

  final Color gain;
  final Color loss;
  final Color neutral;
  final Color gainFlash;
  final Color lossFlash;
  final Color surfaceRaised;
  final Color divider;

  static const dark = TradingColors(
    gain: Color(0xFF26C281),
    loss: Color(0xFFF0524F),
    neutral: Color(0xFF8A8F98),
    gainFlash: Color(0x2E26C281), // 18%
    lossFlash: Color(0x2EF0524F),
    surfaceRaised: Color(0xFF1D2026),
    divider: Color(0xFF262A31),
  );

  static const light = TradingColors(
    gain: Color(0xFF0F8A5F),
    loss: Color(0xFFC62828),
    neutral: Color(0xFF5F6670),
    gainFlash: Color(0x1F0F8A5F), // 12%
    lossFlash: Color(0x1FC62828),
    surfaceRaised: Color(0xFFFFFFFF),
    divider: Color(0xFFE3E5E8),
  );

  /// Colour for a signed value: gain above zero, loss below, neutral at zero.
  Color forSign(int sign) => sign > 0 ? gain : (sign < 0 ? loss : neutral);

  @override
  TradingColors copyWith({
    Color? gain,
    Color? loss,
    Color? neutral,
    Color? gainFlash,
    Color? lossFlash,
    Color? surfaceRaised,
    Color? divider,
  }) {
    return TradingColors(
      gain: gain ?? this.gain,
      loss: loss ?? this.loss,
      neutral: neutral ?? this.neutral,
      gainFlash: gainFlash ?? this.gainFlash,
      lossFlash: lossFlash ?? this.lossFlash,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      divider: divider ?? this.divider,
    );
  }

  @override
  TradingColors lerp(TradingColors? other, double t) {
    if (other == null) return this;
    return TradingColors(
      gain: Color.lerp(gain, other.gain, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      gainFlash: Color.lerp(gainFlash, other.gainFlash, t)!,
      lossFlash: Color.lerp(lossFlash, other.lossFlash, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
    );
  }
}

extension TradingColorsX on BuildContext {
  TradingColors get tradingColors => Theme.of(this).extension<TradingColors>() ?? TradingColors.dark;
}
