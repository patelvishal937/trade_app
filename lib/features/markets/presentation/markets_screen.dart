import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/routes.dart';
import '../../../core/settings/settings_action.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../market/application/feed_config.dart';
import '../../../market/data/stock_catalog.dart';
import '../../../market/presentation/quote_row.dart';

/// All ten stocks with live prices. Tap a row to trade it.
class MarketsScreen extends StatelessWidget {
  const MarketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const stocks = StockCatalog.stocks;
    return Scaffold(
      appBar: AppBar(title: const Text('Markets'), actions: const [FeedStatusChip(), SettingsAction()]),
      body: ListView.separated(
        itemCount: stocks.length,
        separatorBuilder: (_, _) => const Divider(height: 1, indent: AppDimens.gutter),
        itemBuilder: (context, index) {
          final symbol = stocks[index].symbol;
          return QuoteRow(key: ValueKey(symbol), symbol: symbol, onTap: () => openTicket(context, symbol));
        },
      ),
    );
  }
}

/// "● Live · 20/s" or "Paused". Opens settings, where the feed is controlled.
class FeedStatusChip extends ConsumerWidget {
  const FeedStatusChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedConfigProvider);
    final theme = Theme.of(context);
    final total = (feed.ticksPerSecondPerSymbol * StockCatalog.stocks.length).round();
    final color = feed.running ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant;
    return Tooltip(
      message: 'Market feed settings',
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radius),
        onTap: () => context.push(Routes.settings),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.gap, vertical: AppDimens.gapSmall),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(feed.running ? Icons.circle : Icons.pause_circle_outline, size: 10, color: color),
              const SizedBox(width: AppDimens.gapSmall + 2),
              Text(feed.running ? 'Live · $total/s' : 'Paused', style: AppTextStyles.change.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
