import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/money/money.dart';
import 'package:trade_app/market/data/mock_market_data_source.dart';
import 'package:trade_app/market/data/stock_catalog.dart';

void main() {
  MockMarketDataSource build({int seed = 7}) =>
      MockMarketDataSource(previousClose: StockCatalog.previousClose, random: Random(seed));

  test('every tick is a multiple of ₹0.05 within ±20% of previous close', () {
    final source = build();
    for (var i = 0; i < 20000; i++) {
      final tick = source.emitNext();
      final close = StockCatalog.previousClose[tick.symbol]!;
      expect(tick.price.paise % Money.tickSizePaise, 0);
      expect(tick.price.paise, greaterThanOrEqualTo(close.paise * 80 ~/ 100 - Money.tickSizePaise));
      expect(tick.price.paise, lessThanOrEqualTo(close.paise * 120 ~/ 100));
    }
    source.dispose();
  });

  test('a single move never exceeds 0.3% of the price', () {
    final source = build();
    final last = Map.of(StockCatalog.previousClose);
    for (var i = 0; i < 5000; i++) {
      final tick = source.emitNext();
      final before = last[tick.symbol]!;
      final move = (tick.price - before).paise.abs();
      expect(move, lessThanOrEqualTo(max(Money.tickSizePaise, before.paise * 30 ~/ 10000)));
      last[tick.symbol] = tick.price;
    }
    source.dispose();
  });

  test('the same seed gives the same ticks', () {
    final a = build(seed: 42);
    final b = build(seed: 42);
    for (var i = 0; i < 100; i++) {
      final ta = a.emitNext();
      final tb = b.emitNext();
      expect(ta.symbol, tb.symbol);
      expect(ta.price, tb.price);
    }
    a.dispose();
    b.dispose();
  });

  test('tick rate is clamped and the timer emits at roughly that rate', () async {
    final source = build()..setTickRate(100);
    expect(source.ticksPerSecondPerSymbol, MockMarketDataSource.maxRate);

    source.setTickRate(5); // 50 ticks/sec overall
    var count = 0;
    final sub = source.ticks.listen((_) => count++);
    source.start();
    await Future<void>.delayed(const Duration(milliseconds: 500));
    source.stop();
    await sub.cancel();
    expect(count, inInclusiveRange(10, 40));
    source.dispose();
  });
}
