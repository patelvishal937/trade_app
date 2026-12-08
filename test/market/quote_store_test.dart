import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/money/money.dart';
import 'package:trade_app/market/application/market_providers.dart';
import 'package:trade_app/market/domain/quote.dart';
import 'package:trade_app/market/domain/tick.dart';

import '../support/fake_market_data_source.dart';

void main() {
  late FakeMarketDataSource feed;
  late ProviderContainer container;

  setUp(() {
    feed = FakeMarketDataSource();
    container = ProviderContainer(overrides: [marketDataSourceProvider.overrideWithValue(feed)]);
  });

  tearDown(() {
    container.dispose();
    feed.dispose();
  });

  test('starts every symbol at its previous close', () {
    final quote = container.read(quoteProvider('TCS'));
    expect(quote.ltp, Money.rupees('4100'));
    expect(quote.change, Money.zero);
    expect(quote.direction, PriceDirection.flat);
  });

  test('a tick updates change, percent and direction', () async {
    container.read(quoteStoreProvider);
    feed.emit(Tick(symbol: 'TCS', price: Money.rupees('4141'), at: DateTime(2026)));
    await Future<void>.delayed(Duration.zero);

    final quote = container.read(quoteProvider('TCS'));
    expect(quote.ltp, Money.rupees('4141'));
    expect(quote.change, Money.rupees('41'));
    expect(quote.changeBps, 100);
    expect(quote.direction, PriceDirection.up);
  });

  test('a tick on one symbol does not notify listeners of another', () async {
    var tcsNotifications = 0;
    var relianceNotifications = 0;
    container.listen(quoteProvider('TCS'), (_, _) => tcsNotifications++);
    container.listen(quoteProvider('RELIANCE'), (_, _) => relianceNotifications++);

    for (var i = 1; i <= 5; i++) {
      feed.emit(Tick(symbol: 'RELIANCE', price: Money.paise(295000 + i * 5), at: DateTime(2026, 1, 1, 0, 0, i)));
      await Future<void>.delayed(Duration.zero);
    }

    expect(relianceNotifications, 5);
    expect(tcsNotifications, 0);
  });

  test('price reader returns the price at the moment it is called', () async {
    container.read(quoteStoreProvider);
    final read = container.read(priceReaderProvider);
    expect(read('INFY'), Money.rupees('1850'));

    feed.emit(Tick(symbol: 'INFY', price: Money.rupees('1851.05'), at: DateTime(2026)));
    await Future<void>.delayed(Duration.zero);
    expect(read('INFY'), Money.rupees('1851.05'));
    expect(read('UNKNOWN'), isNull);
  });
}
