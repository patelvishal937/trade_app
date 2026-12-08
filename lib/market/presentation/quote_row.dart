import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money_format.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/price_flash.dart';
import '../../core/money/money.dart';
import '../../core/theme/trading_colors.dart';
import '../../core/widgets/sparkline.dart';
import '../../core/widgets/symbol_avatar.dart';
import '../application/market_providers.dart';
import '../application/price_history.dart';
import '../data/stock_catalog.dart';
import '../domain/quote.dart';

class QuoteRow extends StatelessWidget {
  const QuoteRow({super.key, required this.symbol, this.onTap, this.leading, this.showSparkline = true});

  final String symbol;
  final VoidCallback? onTap;
  final Widget? leading;
  final bool showSparkline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: AppDimens.rowHeight,
        child: Padding(
          padding: EdgeInsets.only(left: leading == null ? AppDimens.gutter : 0, right: AppDimens.gutter),
          child: Row(
            children: [
              ?leading,
              SymbolAvatar(symbol: symbol, size: 42),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      symbol,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.symbol.copyWith(color: theme.colorScheme.onSurface),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${StockCatalog.nameOf(symbol)} · NSE',
                      style: AppTextStyles.caption.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (showSparkline) ...[
                const SizedBox(width: AppDimens.gap),
                SizedBox(width: 48, height: 24, child: SymbolSparkline(symbol: symbol)),
              ],
              const SizedBox(width: AppDimens.gap),
              _LivePrice(symbol: symbol),
            ],
          ),
        ),
      ),
    );
  }
}

class SymbolSparkline extends ConsumerWidget {
  const SymbolSparkline({super.key, required this.symbol, this.fill = false, this.strokeWidth = 1.6});

  final String symbol;
  final bool fill;
  final double strokeWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = ref.watch(sparklineProvider(symbol));
    final sign = ref.watch(quoteProvider(symbol).select((quote) => quote.change.paise.sign));
    return Sparkline(
      points: points,
      color: context.tradingColors.forSign(sign == 0 ? 1 : sign),
      fill: fill,
      strokeWidth: strokeWidth,
    );
  }
}

class _LivePrice extends ConsumerWidget {
  const _LivePrice({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 84),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          PriceFlash(
            direction: quote.direction.sign,
            version: quote.updatedAt,
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              child: Text(
                MoneyFormat.rupees(quote.ltp),
                style: AppTextStyles.price.copyWith(color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: ChangePill(change: quote.change, basisPoints: quote.changeBps),
          ),
        ],
      ),
    );
  }
}

class ChangePill extends StatelessWidget {
  const ChangePill({
    super.key,
    required this.change,
    required this.basisPoints,
    this.showCurrency = false,
    this.filled = false,
    this.style = AppTextStyles.change,
  });

  final Money change;
  final int basisPoints;
  final bool showCurrency;
  final bool filled;
  final TextStyle style;

  static final RegExp _sign = RegExp('^[+−]');

  @override
  Widget build(BuildContext context) {
    final sign = change.paise.sign;
    final color = context.tradingColors.forSign(sign);
    final percent = MoneyFormat.signedPercent(basisPoints).replaceFirst(_sign, '');
    final text = showCurrency ? '${MoneyFormat.rupees(Money.paise(change.paise.abs()))} ($percent)' : percent;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (sign != 0) ...[
          Text(
            sign > 0 ? '▲' : '▼',
            style: TextStyle(fontSize: (style.fontSize ?? 13) * 0.62, color: color),
          ),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.fade,
            style: style.copyWith(color: color),
          ),
        ),
      ],
    );
    if (!filled) return content;
    return DecoratedBox(
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), child: content),
    );
  }
}

extension PriceDirectionSign on PriceDirection {
  int get sign => switch (this) {
    PriceDirection.up => 1,
    PriceDirection.down => -1,
    PriceDirection.flat => 0,
  };
}
