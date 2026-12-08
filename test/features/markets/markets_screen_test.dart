import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/money/money.dart';
import 'package:trade_app/market/data/stock_catalog.dart';
import 'package:trade_app/market/domain/tick.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('lists every stock and updates a row on its tick', (tester) async {
    final app = await TestApp.pump(tester, at: '/markets');

    for (final stock in StockCatalog.stocks) {
      expect(find.text(stock.symbol), findsWidgets); // ITC is also its company name
    }
    expect(find.text('4,100.00'), findsOneWidget); // TCS previous close

    app.feed.emit(Tick(symbol: 'TCS', price: Money.rupees('4141'), at: DateTime(2026)));
    await app.settle(tester);

    expect(find.text('4,141.00'), findsOneWidget);
    expect(find.text('▲ +41.00 (+1.00%)'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('tapping a row opens its ticket', (tester) async {
    final app = await TestApp.pump(tester, at: '/markets');

    await tester.tap(find.text('INFY'));
    await app.settle(tester);

    expect(find.text('Buy INFY'), findsWidgets);
    await app.dispose(tester);
  });
}
