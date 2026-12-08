import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'market_providers.dart';

class PriceHistory extends Notifier<Map<String, List<int>>> {
  static const int length = 60;
  static const Duration interval = Duration(seconds: 1);

  @override
  Map<String, List<int>> build() {
    final timer = Timer.periodic(interval, (_) => _sample());
    ref.onDispose(timer.cancel);
    final quotes = ref.read(quoteStoreProvider);
    return Map.unmodifiable({for (final quote in quotes.values) quote.symbol: _seed(quote.symbol, quote.ltp.paise)});
  }

  void _sample() {
    final quotes = ref.read(quoteStoreProvider);
    state = Map.unmodifiable({
      for (final entry in state.entries)
        entry.key: List<int>.unmodifiable([...entry.value.skip(1), quotes[entry.key]?.ltp.paise ?? entry.value.last]),
    });
  }

  static List<int> _seed(String symbol, int close) {
    var seed = 0;
    for (final unit in symbol.codeUnits) {
      seed = (seed * 31 + unit) & 0x7fffffff;
    }
    final random = Random(seed);
    final points = <int>[close];
    var price = close.toDouble();
    for (var i = 1; i < length; i++) {
      price *= 1 + (random.nextDouble() - 0.5) * 0.006;
      points.add(price.round());
    }
    return List<int>.unmodifiable(points.reversed);
  }
}

final priceHistoryProvider = NotifierProvider<PriceHistory, Map<String, List<int>>>(PriceHistory.new);

final sparklineProvider = Provider.family<List<int>, String>(
  (ref, symbol) => ref.watch(priceHistoryProvider.select((history) => history[symbol] ?? const <int>[])),
);

final marketIndexProvider = Provider<int>((ref) {
  final quotes = ref.watch(quoteStoreProvider);
  if (quotes.isEmpty) return 0;
  var total = 0;
  for (final quote in quotes.values) {
    total += quote.ltp.paise * 1000000 ~/ quote.previousClose.paise;
  }
  return total ~/ quotes.length;
});

final marketIndexHistoryProvider = Provider<List<int>>((ref) {
  final history = ref.watch(priceHistoryProvider);
  final quotes = ref.read(quoteStoreProvider);
  if (history.isEmpty) return const [];
  final result = List<int>.filled(PriceHistory.length, 0);
  for (final entry in history.entries) {
    final close = quotes[entry.key]?.previousClose.paise ?? 1;
    for (var i = 0; i < entry.value.length && i < result.length; i++) {
      result[i] += entry.value[i] * 1000000 ~/ close;
    }
  }
  return [for (final value in result) value ~/ history.length];
});
