import 'package:flutter/material.dart';

import '../theme/trading_colors.dart';

class SymbolAvatar extends StatelessWidget {
  const SymbolAvatar({super.key, required this.symbol, this.size = 40});

  final String symbol;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = TradingColors.colorFor(symbol);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF040606) : const Color(0xFF0E1415),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: Colors.white.withValues(alpha: dark ? 0.06 : 0)),
      ),
      child: Text(
        symbol.substring(0, symbol.length < 2 ? symbol.length : 2),
        style: TextStyle(fontSize: size * 0.36, fontWeight: FontWeight.w700, color: color, letterSpacing: -0.5),
      ),
    );
  }
}
