import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_dimens.dart';
import '../../../market/data/stock_catalog.dart';
import '../application/watchlist_providers.dart';

/// Lists the ten stocks with a tick for those already in the watchlist.
/// Tapping a stock adds or removes it straight away.
Future<void> showStockPicker(BuildContext context, {required int watchlistId}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _StockPickerSheet(watchlistId: watchlistId),
  );
}

class _StockPickerSheet extends ConsumerWidget {
  const _StockPickerSheet({required this.watchlistId});

  final int watchlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlist = ref.watch(
      watchlistsProvider.select((lists) => lists.value?.where((w) => w.id == watchlistId).firstOrNull),
    );
    final controller = ref.read(watchlistsProvider.notifier);
    final inList = watchlist?.symbols.toSet() ?? const <String>{};
    final theme = Theme.of(context);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppDimens.gutter, 0, AppDimens.gutter, AppDimens.gap),
              child: Text('Add stocks to ${watchlist?.name ?? 'watchlist'}', style: theme.textTheme.titleMedium),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final stock in StockCatalog.stocks)
                    CheckboxListTile(
                      value: inList.contains(stock.symbol),
                      title: Text(stock.symbol),
                      subtitle: Text(stock.name),
                      onChanged: (checked) {
                        if (checked ?? false) {
                          controller.addSymbol(watchlistId, stock.symbol);
                        } else {
                          controller.removeSymbol(watchlistId, stock.symbol);
                        }
                      },
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppDimens.gutter),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
