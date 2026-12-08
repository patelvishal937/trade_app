import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/result.dart';
import '../../../core/routing/routes.dart';
import '../../../core/settings/settings_action.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/trading_colors.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../market/presentation/quote_row.dart';
import '../application/watchlist_providers.dart';
import '../domain/watchlist.dart';
import 'stock_picker_sheet.dart';
import 'watchlist_name_dialog.dart';

class WatchlistsScreen extends ConsumerWidget {
  const WatchlistsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlists = ref.watch(watchlistsProvider);
    final selectedId = ref.watch(selectedWatchlistIdProvider);
    final lists = watchlists.value ?? const <Watchlist>[];
    final selected = lists.where((w) => w.id == selectedId).firstOrNull ?? lists.firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Watchlists'),
        actions: [
          if (selected != null)
            IconButton(
              icon: const Icon(Icons.playlist_add),
              tooltip: 'Add stocks',
              onPressed: () => showStockPicker(context, watchlistId: selected.id),
            ),
          if (selected != null) _WatchlistMenu(watchlist: selected),
          const SettingsAction(),
        ],
      ),
      body: AsyncValueView(
        value: watchlists,
        onRetry: () => ref.invalidate(watchlistsProvider),
        data: (lists) {
          if (lists.isEmpty || selected == null) {
            return EmptyState(
              icon: Icons.bookmark_border,
              title: 'No watchlists yet',
              message: 'Create a watchlist to follow the stocks you care about.',
              actionLabel: 'Create watchlist',
              onAction: () => _createWatchlist(context, ref),
            );
          }
          return Column(
            children: [
              _WatchlistChips(lists: lists, selectedId: selected.id),
              const Divider(height: 1),
              Expanded(child: _WatchlistBody(watchlist: selected)),
            ],
          );
        },
      ),
    );
  }
}

Future<void> _createWatchlist(BuildContext context, WidgetRef ref) async {
  await showWatchlistNameDialog(
    context,
    title: 'New watchlist',
    actionLabel: 'Create',
    onSave: (name) async {
      final result = await ref.read(watchlistsProvider.notifier).create(name);
      if (result case Ok(:final value)) ref.read(selectedWatchlistIdProvider.notifier).select(value.id);
      return result;
    },
  );
}

class _WatchlistChips extends ConsumerWidget {
  const _WatchlistChips({required this.lists, required this.selectedId});

  final List<Watchlist> lists;
  final int selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppDimens.gutter, vertical: AppDimens.gap),
        children: [
          for (final list in lists)
            Padding(
              padding: const EdgeInsets.only(right: AppDimens.gap),
              child: ChoiceChip(
                label: Text(list.name),
                selected: list.id == selectedId,
                onSelected: (_) => ref.read(selectedWatchlistIdProvider.notifier).select(list.id),
              ),
            ),
          ActionChip(
            avatar: const Icon(Icons.add, size: 18),
            label: const Text('New'),
            onPressed: () => _createWatchlist(context, ref),
          ),
        ],
      ),
    );
  }
}

enum _MenuAction { rename, delete }

class _WatchlistMenu extends ConsumerWidget {
  const _WatchlistMenu({required this.watchlist});

  final Watchlist watchlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<_MenuAction>(
      tooltip: 'Watchlist options',
      onSelected: (action) => switch (action) {
        _MenuAction.rename => _rename(context, ref),
        _MenuAction.delete => _delete(context, ref),
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: _MenuAction.rename, child: Text('Rename')),
        PopupMenuItem(value: _MenuAction.delete, child: Text('Delete')),
      ],
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref) => showWatchlistNameDialog(
    context,
    title: 'Rename watchlist',
    actionLabel: 'Save',
    initialName: watchlist.name,
    onSave: (name) => ref.read(watchlistsProvider.notifier).rename(watchlist.id, name),
  );

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete "${watchlist.name}"?'),
        content: const Text('The watchlist and its stocks will be removed. Your holdings are not affected.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    final result = await ref.read(watchlistsProvider.notifier).delete(watchlist.id);
    ref.read(selectedWatchlistIdProvider.notifier).select(null);
    if (result case Err(:final failure) when context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }
}

class _WatchlistBody extends ConsumerWidget {
  const _WatchlistBody({required this.watchlist});

  final Watchlist watchlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final symbols = watchlist.symbols;
    if (symbols.isEmpty) {
      return EmptyState(
        icon: Icons.playlist_add,
        title: '${watchlist.name} is empty',
        message: 'Add stocks to see their live prices here.',
        actionLabel: 'Add stocks',
        onAction: () => showStockPicker(context, watchlistId: watchlist.id),
      );
    }
    final controller = ref.read(watchlistsProvider.notifier);
    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      itemCount: symbols.length,
      onReorder: (oldIndex, newIndex) {
        final reordered = [...symbols];
        final moved = reordered.removeAt(oldIndex);
        reordered.insert(newIndex > oldIndex ? newIndex - 1 : newIndex, moved);
        unawaited(controller.reorder(watchlist.id, reordered));
      },
      itemBuilder: (context, index) {
        final symbol = symbols[index];
        return _DismissibleRow(key: ValueKey(symbol), watchlist: watchlist, symbol: symbol, index: index);
      },
    );
  }
}

class _DismissibleRow extends ConsumerWidget {
  const _DismissibleRow({super.key, required this.watchlist, required this.symbol, required this.index});

  final Watchlist watchlist;
  final String symbol;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.tradingColors;
    final theme = Theme.of(context);
    return Dismissible(
      key: ValueKey('dismiss-${watchlist.id}-$symbol'),
      direction: DismissDirection.endToStart,
      background: ColoredBox(
        color: colors.loss,
        child: const Align(
          alignment: Alignment.centerRight,
          child: Padding(
            padding: EdgeInsets.only(right: AppDimens.gutter * 1.5),
            child: Icon(Icons.delete_outline, color: Colors.white),
          ),
        ),
      ),
      onDismissed: (_) => _remove(context, ref),
      child: Material(
        color: theme.scaffoldBackgroundColor,
        child: QuoteRow(
          symbol: symbol,
          onTap: () => openTicket(context, symbol),
          leading: ReorderableDragStartListener(
            index: index,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppDimens.gap + AppDimens.gapSmall),
              child: Icon(Icons.drag_indicator, color: theme.colorScheme.onSurfaceVariant, semanticLabel: 'Reorder'),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(watchlistsProvider.notifier);
    final previousOrder = [...watchlist.symbols];
    final messenger = ScaffoldMessenger.of(context);
    final result = await controller.removeSymbol(watchlist.id, symbol);
    messenger.hideCurrentSnackBar();
    switch (result) {
      case Ok():
        messenger.showSnackBar(
          SnackBar(
            content: Text('Removed $symbol from ${watchlist.name}'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => controller.restoreSymbol(watchlist.id, symbol, previousOrder),
            ),
          ),
        );
      case Err(:final failure):
        messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }
}
