import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/app/app.dart';
import 'package:trade_app/core/database/app_database.dart';
import 'package:trade_app/core/database/database_provider.dart';
import 'package:trade_app/market/application/market_providers.dart';

import 'fake_market_data_source.dart';
import 'test_database.dart';

class TestApp {
  TestApp._(this.db, this.feed);

  final AppDatabase db;
  final FakeMarketDataSource feed;

  static Future<TestApp> pump(WidgetTester tester, {String? at}) async {
    final app = TestApp._(openTestDatabase(), FakeMarketDataSource());
    await tester.binding.setSurfaceSize(const Size(400, 900));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(app.db), marketDataSourceProvider.overrideWithValue(app.feed)],
        child: TradeApp(initialLocation: at),
      ),
    );
    await app.settle(tester);
    return app;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> dispose(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    final closing = db.close();
    await tester.pump(const Duration(seconds: 1));
    await closing;
    feed.dispose();
    await tester.binding.setSurfaceSize(null);
  }
}
