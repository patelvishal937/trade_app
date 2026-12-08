import 'package:flutter/material.dart';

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
    gain: Color(0xFF8FD69A),
    loss: Color(0xFFF2877B),
    neutral: Color(0xFF8E9796),
    gainFlash: Color(0x298FD69A),
    lossFlash: Color(0x29F2877B),
    surfaceRaised: Color(0xFF151D1E),
    divider: Color(0xFF1F2829),
  );

  static const light = TradingColors(
    gain: Color(0xFF2F8F4E),
    loss: Color(0xFFC4473A),
    neutral: Color(0xFF6B7372),
    gainFlash: Color(0x222F8F4E),
    lossFlash: Color(0x22C4473A),
    surfaceRaised: Color(0xFFFFFFFF),
    divider: Color(0xFFE3E7E6),
  );

  static const List<Color> heroGradient = [Color(0xFF9AAE96), Color(0xFF465544), Color(0xFF111819), Color(0xFF0B1011)];

  static const List<Color> palette = [
    Color(0xFF9FD3A3),
    Color(0xFF9DB4D8),
    Color(0xFFC79BC9),
    Color(0xFFE7C389),
    Color(0xFFE79A8E),
    Color(0xFF8CCFCB),
    Color(0xFFC6D68A),
    Color(0xFFE3A97A),
    Color(0xFFA6A8E6),
    Color(0xFFD9CF8A),
  ];

  static Color colorFor(String symbol) {
    var hash = 0;
    for (final unit in symbol.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return palette[hash % palette.length];
  }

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
