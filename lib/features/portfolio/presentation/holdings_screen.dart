import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/money/money_format.dart';
import '../../../core/routing/routes.dart';
import '../../../core/settings/settings_action.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/trading_colors.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/price_text.dart';
import '../../markets/presentation/market_widgets.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/symbol_avatar.dart';
import '../../../market/presentation/quote_row.dart';
import '../application/portfolio_providers.dart';
import '../domain/portfolio_snapshot.dart';
import '../domain/holdings_sort.dart';

class HoldingsScreen extends ConsumerWidget {
  const HoldingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(holdingSymbolsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Holdings'), actions: const [_SortMenu(), SettingsAction()]),
      body: AsyncValueView(
        value: order,
        onRetry: () => ref.invalidate(holdingsProvider),
        data: (order) {
          final symbols = order.symbols;
          if (symbols.isEmpty) {
            return EmptyState(
              icon: Icons.pie_chart_outline,
              title: 'No holdings yet',
              message: 'Stocks you buy show up here with live profit and loss.',
              actionLabel: 'Go to Markets',
              onAction: () => context.go(Routes.markets),
            );
          }
          return CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: PortfolioSummaryCard()),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppDimens.gutter, 26, AppDimens.gutter, 6),
                  child: Text(
                    'Your stocks',
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w500, letterSpacing: -0.4),
                  ),
                ),
              ),
              SliverList.separated(
                itemCount: symbols.length,
                separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
                itemBuilder: (context, index) => HoldingRow(key: ValueKey(symbols[index]), symbol: symbols[index]),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: AppDimens.gutter)),
            ],
          );
        },
      ),
    );
  }
}

class _SortMenu extends ConsumerWidget {
  const _SortMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(holdingsSortProvider);
    return PopupMenuButton<HoldingsSort>(
      icon: const Icon(Icons.sort),
      tooltip: 'Sort by ${current.label}',
      initialValue: current,
      onSelected: ref.read(holdingsSortProvider.notifier).set,
      itemBuilder: (_) => [
        for (final sort in HoldingsSort.values)
          CheckedPopupMenuItem(
            value: sort,
            checked: sort == current,
            child: ListTile(contentPadding: EdgeInsets.zero, title: Text(sort.label), subtitle: Text(sort.description)),
          ),
      ],
    );
  }
}

final class _Allocation {
  const _Allocation(this.parts);

  final List<(String, int)> parts;

  @override
  bool operator ==(Object other) =>
      other is _Allocation && const ListEquality<(String, int)>().equals(other.parts, parts);

  @override
  int get hashCode => const ListEquality<(String, int)>().hash(parts);
}

final _allocationProvider = Provider<_Allocation>((ref) {
  final lines = ref.watch(portfolioSnapshotProvider).value?.lines ?? const <HoldingLine>[];
  final total = lines.fold(0, (sum, line) => sum + line.currentValue.paise);
  if (total <= 0) return const _Allocation([]);
  final sorted = [...lines]..sort((a, b) => b.currentValue.compareTo(a.currentValue));
  return _Allocation([for (final line in sorted) (line.symbol, line.currentValue.paise * 1000 ~/ total)]);
});

class PortfolioSummaryCard extends ConsumerWidget {
  const PortfolioSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(portfolioSummaryProvider);
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    final muted = AppTextStyles.caption.copyWith(color: ink.withValues(alpha: 0.6));

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppDimens.gutter, AppDimens.gapSmall, AppDimens.gutter, 0),
      child: HeroGlow(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Portfolio value',
              style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500, color: muted.color),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: PriceText(summary.currentValue, style: AppTextStyles.display.copyWith(color: ink)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Flexible(
                  child: ChangePill(change: summary.pnl, basisPoints: summary.pnlBps, showCurrency: true, filled: true),
                ),
                const SizedBox(width: 8),
                Text('All time', style: AppTextStyles.change.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: theme.brightness == Brightness.dark ? 0.28 : 0.04),
                borderRadius: BorderRadius.circular(AppDimens.radius),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _HeroFigure(
                          label: 'Invested',
                          value: MoneyFormat.rupees(summary.invested),
                          muted: muted,
                        ),
                      ),
                      Expanded(
                        child: _HeroFigure(
                          label: 'Holdings',
                          value: '${summary.holdingsCount} ${summary.holdingsCount == 1 ? 'stock' : 'stocks'}',
                          muted: muted,
                          end: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const _AllocationBar(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroFigure extends StatelessWidget {
  const _HeroFigure({required this.label, required this.value, required this.muted, this.end = false});

  final String label;
  final String value;
  final TextStyle muted;
  final bool end;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(label, style: muted.copyWith(fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.figure.copyWith(
            fontWeight: FontWeight.w600,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _AllocationBar extends ConsumerWidget {
  const _AllocationBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parts = ref.watch(_allocationProvider).parts;
    if (parts.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppDimens.radiusPill),
          child: SizedBox(
            height: 6,
            child: Row(
              children: [
                for (final (symbol, permille) in parts)
                  Expanded(
                    flex: permille < 1 ? 1 : permille,
                    child: Container(margin: const EdgeInsets.only(right: 2), color: TradingColors.colorFor(symbol)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppDimens.gap + AppDimens.gapSmall),
        Wrap(
          spacing: AppDimens.gutter,
          runSpacing: AppDimens.gap,
          children: [
            for (final (symbol, permille) in parts)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(color: TradingColors.colorFor(symbol), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$symbol ${(permille / 10).toStringAsFixed(1)}%',
                    style: AppTextStyles.caption.copyWith(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class HoldingRow extends ConsumerWidget {
  const HoldingRow({super.key, required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final line = ref.watch(holdingLineProvider(symbol));
    if (line == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final muted = AppTextStyles.caption.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return InkWell(
      onTap: () => openTicket(context, symbol, sell: true),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter, vertical: 14),
        child: Row(
          children: [
            SymbolAvatar(symbol: symbol, size: 42),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    symbol,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.symbol.copyWith(color: theme.colorScheme.onSurface),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${MoneyFormat.quantity(line.quantity)} sh · avg ${MoneyFormat.rupees(line.averageCost)}',
                    style: muted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'LTP ${MoneyFormat.rupees(line.ltp)}',
                    style: muted,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimens.gap),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      MoneyFormat.rupees(line.currentValue),
                      style: AppTextStyles.price.copyWith(color: theme.colorScheme.onSurface),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ChangePill(change: line.pnl, basisPoints: line.pnlBps, showCurrency: true),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
