import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/money/money.dart';
import 'package:trade_app/market/data/stock_catalog.dart';
import 'package:trade_app/market/domain/tick.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('lists every stock and updates a row on its tick', (tester) async {
    final app = await TestApp.pump(tester, at: '/markets');

    final list = find.byType(Scrollable).first;
    for (final stock in StockCatalog.stocks) {
      await tester.scrollUntilVisible(find.text('${stock.name} · NSE'), 200, scrollable: list);
      expect(find.text(stock.symbol), findsWidgets);
    }
    await tester.scrollUntilVisible(find.text('Tata Consultancy Services · NSE'), -200, scrollable: list);
    expect(find.text('₹4,100.00'), findsWidgets);

    app.feed.emit(Tick(symbol: 'TCS', price: Money.rupees('4141'), at: DateTime(2026)));
    await app.settle(tester);

    expect(find.text('₹4,141.00'), findsWidgets);
    expect(find.text('4,100.00'), findsNothing);
    expect(find.text('1.00%'), findsWidgets);
    await app.dispose(tester);
  });

  testWidgets('tapping a row opens its ticket', (tester) async {
    final app = await TestApp.pump(tester, at: '/markets');

    final row = find.text('Infosys · NSE');
    await tester.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(row);
    await app.settle(tester);

    expect(find.text('Buy INFY'), findsWidgets);
    await app.dispose(tester);
  });
}
