import 'package:flutter/material.dart';

import '../money/money.dart';
import '../money/money_format.dart';
import '../theme/app_text_styles.dart';
import '../theme/trading_colors.dart';

/// "▲ +12.40 (+0.42%)" in the gain or loss colour.
///
/// Direction is shown three ways (glyph, sign and colour), never by colour
/// alone.
class ChangeText extends StatelessWidget {
  const ChangeText({
    super.key,
    required this.change,
    required this.basisPoints,
    this.style = AppTextStyles.change,
    this.showCurrency = false,
    this.textAlign = TextAlign.end,
  });

  final Money change;
  final int basisPoints;
  final TextStyle style;
  final bool showCurrency;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final sign = change.paise.sign;
    final glyph = sign > 0 ? '▲ ' : (sign < 0 ? '▼ ' : '');
    final amount = showCurrency ? MoneyFormat.signedRupees(change) : MoneyFormat.signedAmount(change);
    return Text(
      '$glyph$amount (${MoneyFormat.signedPercent(basisPoints)})',
      style: style.copyWith(color: context.tradingColors.forSign(sign)),
      maxLines: 1,
      overflow: TextOverflow.fade,
      softWrap: false,
      textAlign: textAlign,
    );
  }
}
