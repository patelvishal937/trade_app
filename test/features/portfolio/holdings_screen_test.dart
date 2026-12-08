import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/money/money.dart';
import 'package:trade_app/features/trading/data/drift_trade_ledger.dart';
import 'package:trade_app/features/trading/domain/order.dart';
import 'package:trade_app/market/domain/tick.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('summary and rows stay in step while prices tick', (tester) async {
    final app = await TestApp.pump(tester, at: '/markets');
    final ledger = DriftTradeLedger(app.db);
    await ledger.execute(const OrderRequest(symbol: 'TCS', side: OrderSide.buy, quantity: 10), Money.rupees('4100'));
    await ledger.execute(const OrderRequest(symbol: 'INFY', side: OrderSide.buy, quantity: 5), Money.rupees('1850'));
    await app.settle(tester);

    // A tick lands in the same frame the Holdings tab is first built.
    app.feed.emit(Tick(symbol: 'TCS', price: Money.rupees('4200'), at: DateTime(2026, 1, 1, 9)));
    await tester.tap(find.text('Holdings'));
    app.feed.emit(Tick(symbol: 'INFY', price: Money.rupees('1800'), at: DateTime(2026, 1, 1, 9, 1)));
    await app.settle(tester);

    // TCS +₹1,000, INFY −₹250 → total +₹750 on ₹50,250 invested.
    expect(find.text('₹51,000.00'), findsWidgets); // current value of the portfolio
    expect(find.text('▲ +₹750.00 (+1.49%)'), findsOneWidget);
    expect(find.text('TCS'), findsOneWidget);
    expect(find.text('INFY'), findsOneWidget);

    // Burst of ticks while the screen is visible.
    for (var i = 1; i <= 50; i++) {
      app.feed.emit(
        Tick(symbol: i.isEven ? 'TCS' : 'INFY', price: Money.rupees('${1800 + i}'), at: DateTime(2026, 1, 1, 10, 0, i)),
      );
      if (i % 5 == 0) await tester.pump(const Duration(milliseconds: 16));
    }
    await app.settle(tester);

    expect(tester.takeException(), isNull);
    await app.dispose(tester);
  });

  testWidgets('shows the empty state with no holdings', (tester) async {
    final app = await TestApp.pump(tester, at: '/holdings');

    expect(find.text('No holdings yet'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Go to Markets'), findsOneWidget);
    await app.dispose(tester);
  });
}
