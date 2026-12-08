import 'package:flutter/material.dart';

import '../money/money.dart';
import '../money/money_format.dart';

class PriceText extends StatelessWidget {
  const PriceText(this.value, {super.key, required this.style, this.currency = true, this.dimDecimals = true});

  final Money value;
  final TextStyle style;
  final bool currency;
  final bool dimDecimals;

  @override
  Widget build(BuildContext context) {
    final text = currency ? MoneyFormat.rupees(value) : MoneyFormat.amount(value);
    final dot = text.lastIndexOf('.');
    final color = style.color ?? DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, dot)),
          TextSpan(
            text: text.substring(dot),
            style: dimDecimals ? TextStyle(color: color.withValues(alpha: 0.5)) : null,
          ),
        ],
      ),
      style: style.copyWith(color: color),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.fade,
    );
  }
}
