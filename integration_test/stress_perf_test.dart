import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:trade_app/app/app.dart';
import 'package:trade_app/core/database/app_database.dart';
import 'package:trade_app/core/database/database_provider.dart';
import 'package:trade_app/features/trading/data/drift_trade_ledger.dart';
import 'package:trade_app/features/trading/domain/order.dart';
import 'package:trade_app/market/application/feed_config.dart';
import 'package:trade_app/market/application/market_providers.dart';
import 'package:trade_app/market/data/mock_market_data_source.dart';
import 'package:trade_app/market/data/stock_catalog.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('screens stay smooth at 100 ticks per second', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    final feed = MockMarketDataSource(
      previousClose: StockCatalog.previousClose,
      random: Random(42),
      ticksPerSecondPerSymbol: FeedPreset.stress.ticksPerSecondPerSymbol,
    );
    final ledger = DriftTradeLedger(db);
    for (final symbol in ['RELIANCE', 'TCS', 'INFY', 'SBIN', 'ITC']) {
      await ledger.execute(
        OrderRequest(symbol: symbol, side: OrderSide.buy, quantity: 10),
        StockCatalog.previousClose[symbol]!,
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          marketDataSourceProvider.overrideWith((ref) {
            ref.onDispose(feed.dispose);
            feed.start();
            return feed;
          }),
        ],
        child: const TradeApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    Future<void> measure(String screen, String tab) async {
      if (tab != 'Markets') {
        await tester.tap(find.text(tab).last);
        await tester.pump(const Duration(seconds: 1));
      }
      await binding.traceAction(() => Future<void>.delayed(const Duration(seconds: 10)), reportKey: screen);
    }

    await measure('markets_stress', 'Markets');
    await measure('watchlist_stress', 'Watchlists');
    await measure('holdings_stress', 'Holdings');

    await tester.pumpWidget(const SizedBox.shrink());
    await db.close();
  });
}
