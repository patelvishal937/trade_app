import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/money/money_format.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/change_text.dart';
import '../../core/widgets/price_flash.dart';
import '../application/market_providers.dart';
import '../data/stock_catalog.dart';
import '../domain/quote.dart';

/// A 64 px row: symbol and company on the left, live price and change on
/// the right. Used by Markets and every watchlist.
///
/// Only the price block watches the quote, so a tick rebuilds two text
/// widgets, never the whole row or its neighbours.
class QuoteRow extends StatelessWidget {
  const QuoteRow({super.key, required this.symbol, this.onTap, this.leading});

  final String symbol;
  final VoidCallback? onTap;
  final Widget? leading;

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
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(symbol, style: AppTextStyles.symbol.copyWith(color: theme.colorScheme.onSurface)),
                    const SizedBox(height: AppDimens.gapSmall),
                    Text(
                      StockCatalog.nameOf(symbol),
                      style: AppTextStyles.caption.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimens.gap),
              _LivePrice(symbol: symbol),
            ],
          ),
        ),
      ),
    );
  }
}

class _LivePrice extends ConsumerWidget {
  const _LivePrice({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    return PriceFlash(
      direction: quote.direction.sign,
      version: quote.updatedAt,
      borderRadius: BorderRadius.circular(AppDimens.radiusSmall),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.gap, vertical: AppDimens.gapSmall),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              MoneyFormat.amount(quote.ltp),
              style: AppTextStyles.price.copyWith(color: Theme.of(context).colorScheme.onSurface),
            ),
            const SizedBox(height: AppDimens.gapSmall),
            ChangeText(change: quote.change, basisPoints: quote.changeBps),
          ],
        ),
      ),
    );
  }
}

extension PriceDirectionSign on PriceDirection {
  /// 1 up, -1 down, 0 flat.
  int get sign => switch (this) {
    PriceDirection.up => 1,
    PriceDirection.down => -1,
    PriceDirection.flat => 0,
  };
}
