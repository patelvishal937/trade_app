import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/stock_catalog.dart';
import '../domain/quote.dart';
import '../domain/tick.dart';
import 'market_providers.dart';

class QuoteStore extends Notifier<Map<String, Quote>> {
  @override
  Map<String, Quote> build() {
    final source = ref.watch(marketDataSourceProvider);
    final subscription = source.ticks.listen(_onTick);
    ref.onDispose(subscription.cancel);

    final now = DateTime.now();
    return Map.unmodifiable({
      for (final entry in StockCatalog.previousClose.entries)
        entry.key: Quote.initial(symbol: entry.key, previousClose: entry.value, at: now),
    });
  }

  void _onTick(Tick tick) {
    final current = state[tick.symbol];
    if (current == null) return;
    state = Map.unmodifiable({...state, tick.symbol: current.next(tick)});
  }
}
