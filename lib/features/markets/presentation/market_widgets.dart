import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/money/money.dart';
import '../../../core/money/money_format.dart';
import '../../../core/routing/routes.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/trading_colors.dart';
import '../../../core/widgets/price_text.dart';
import '../../../core/widgets/sparkline.dart';
import '../../../core/widgets/symbol_avatar.dart';
import '../../../market/application/market_providers.dart';
import '../../../market/application/price_history.dart';
import '../../../market/presentation/quote_row.dart';

const int _indexBase = 1000000;

final class _Ranking {
  const _Ranking(this.symbols);

  final List<String> symbols;

  @override
  bool operator ==(Object other) => other is _Ranking && const ListEquality<String>().equals(other.symbols, symbols);

  @override
  int get hashCode => const ListEquality<String>().hash(symbols);
}

final _moversProvider = Provider<_Ranking>((ref) {
  final quotes = ref.watch(quoteStoreProvider).values.toList()..sort((a, b) => b.changeBps.compareTo(a.changeBps));
  final symbols = [for (final quote in quotes) quote.symbol];
  return _Ranking([...symbols.take(3), ...symbols.reversed.take(3)]);
});

class HeroGlow extends StatelessWidget {
  const HeroGlow({super.key, required this.child, this.padding = const EdgeInsets.all(20)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: surface,
          gradient: dark
              ? const RadialGradient(
                  center: Alignment(0.9, -1.1),
                  radius: 1.5,
                  colors: TradingColors.heroGradient,
                  stops: [0, 0.38, 0.8, 1],
                )
              : null,
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class MarketIndexCard extends StatelessWidget {
  const MarketIndexCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.62);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppDimens.gutter, AppDimens.gapSmall, AppDimens.gutter, 0),
      child: HeroGlow(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Trade 10 Index',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500, color: muted),
                  ),
                ),
                const LiveBadge(),
              ],
            ),
            const SizedBox(height: 14),
            const _IndexValue(),
            const SizedBox(height: 18),
            const SizedBox(height: 96, child: _IndexChart()),
            const SizedBox(height: 10),
            Text(
              'Equal-weight index of all 10 stocks · base 10,000',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _IndexValue extends ConsumerWidget {
  const _IndexValue();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(marketIndexProvider);
    final change = value - _indexBase;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: PriceText(
            Money.paise(value),
            currency: false,
            style: AppTextStyles.display.copyWith(color: theme.colorScheme.onSurface),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Flexible(
              child: ChangePill(change: Money.paise(change), basisPoints: change ~/ 100, showCurrency: false),
            ),
            const SizedBox(width: 6),
            Text('· Today', style: AppTextStyles.change.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
      ],
    );
  }
}

class _IndexChart extends ConsumerWidget {
  const _IndexChart();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final points = ref.watch(marketIndexHistoryProvider);
    final up = points.isEmpty || points.last >= _indexBase;
    final colors = context.tradingColors;
    return Sparkline(points: points, color: up ? colors.gain : colors.loss, fill: true, strokeWidth: 2.2);
  }
}

class LiveBadge extends StatefulWidget {
  const LiveBadge({super.key, this.label = 'Live'});

  final String label;

  @override
  State<LiveBadge> createState() => _LiveBadgeState();
}

class _LiveBadgeState extends State<LiveBadge> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _pulse.value = 1;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = context.tradingColors.gain;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.28),
        borderRadius: BorderRadius.circular(AppDimens.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeTransition(
              opacity: Tween<double>(begin: 0.25, end: 1).animate(_pulse),
              child: Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
            const SizedBox(width: 6),
            Text(
              widget.label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.6,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppDimens.gutter, 26, AppDimens.gutter, 12),
      child: Row(
        children: [
          Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w500, letterSpacing: -0.4)),
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}

class TopMovers extends ConsumerWidget {
  const TopMovers({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movers = ref.watch(_moversProvider).symbols;
    return SizedBox(
      height: 156,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
        itemCount: movers.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppDimens.gap + AppDimens.gapSmall),
        itemBuilder: (context, index) => _MoverCard(key: ValueKey('mover-${movers[index]}'), symbol: movers[index]),
      ),
    );
  }
}

class _MoverCard extends ConsumerWidget {
  const _MoverCard({super.key, required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(AppDimens.radiusLarge),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openTicket(context, symbol),
        child: Container(
          width: 150,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SymbolAvatar(symbol: symbol, size: 30),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      symbol,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.symbol.copyWith(fontSize: 14, color: theme.colorScheme.onSurface),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(child: SymbolSparkline(symbol: symbol, fill: true)),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  MoneyFormat.rupees(quote.ltp),
                  style: AppTextStyles.price.copyWith(fontSize: 15, color: theme.colorScheme.onSurface),
                ),
              ),
              const SizedBox(height: 2),
              ChangePill(
                change: quote.change,
                basisPoints: quote.changeBps,
                style: AppTextStyles.change.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
