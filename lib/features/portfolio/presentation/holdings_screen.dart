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
import '../../../core/widgets/change_text.dart';
import '../../../core/widgets/empty_state.dart';
import '../application/portfolio_providers.dart';
import '../domain/holdings_sort.dart';

/// Holdings with live P&L, a summary that equals the sum of the rows, and a
/// sort menu.
///
/// The list watches only the row order; each row watches its own line and
/// the summary watches only the totals.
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
              SliverList.separated(
                itemCount: symbols.length,
                separatorBuilder: (_, _) => const Divider(height: 1, indent: AppDimens.gutter),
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

class PortfolioSummaryCard extends ConsumerWidget {
  const PortfolioSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(portfolioSummaryProvider);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);

    return Card(
      margin: const EdgeInsets.all(AppDimens.gutter),
      child: Padding(
        padding: const EdgeInsets.all(AppDimens.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Current value', style: muted),
            const SizedBox(height: AppDimens.gapSmall),
            Text(MoneyFormat.rupees(summary.currentValue), style: AppTextStyles.figureLarge),
            const SizedBox(height: AppDimens.gutter),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Invested', style: muted),
                      const SizedBox(height: AppDimens.gapSmall),
                      Text(MoneyFormat.rupees(summary.invested), style: AppTextStyles.figure),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Total P&L', style: muted),
                    const SizedBox(height: AppDimens.gapSmall),
                    ChangeText(
                      change: summary.pnl,
                      basisPoints: summary.pnlBps,
                      showCurrency: true,
                      style: AppTextStyles.figure,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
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
      child: SizedBox(
        height: AppDimens.rowHeight + AppDimens.gutter,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(symbol, style: AppTextStyles.symbol.copyWith(color: theme.colorScheme.onSurface)),
                    const SizedBox(height: AppDimens.gapSmall),
                    Text(
                      '${MoneyFormat.quantity(line.quantity)} shares · avg ${MoneyFormat.amount(line.averageCost)}',
                      style: muted,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppDimens.gapSmall),
                    Text('LTP ${MoneyFormat.amount(line.ltp)}', style: muted),
                  ],
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    MoneyFormat.rupees(line.currentValue),
                    style: AppTextStyles.price.copyWith(color: theme.colorScheme.onSurface),
                  ),
                  const SizedBox(height: AppDimens.gapSmall),
                  ChangeText(change: line.pnl, basisPoints: line.pnlBps),
                  const SizedBox(height: AppDimens.gapSmall),
                  Text(
                    'Invested ${MoneyFormat.amount(line.invested)}',
                    style: muted.copyWith(color: context.tradingColors.neutral),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
