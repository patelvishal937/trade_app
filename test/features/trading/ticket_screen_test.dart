import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trade_app/core/money/money.dart';
import 'package:trade_app/market/domain/tick.dart';

import '../../support/test_app.dart';

void main() {
  final quantity = find.byKey(const ValueKey('quantity'));
  final submit = find.byKey(const ValueKey('submit'));

  testWidgets('shows the validation error inline and places nothing', (tester) async {
    final app = await TestApp.pump(tester, at: '/trade/TCS');

    await tester.enterText(quantity, '0');
    await tester.tap(submit);
    await app.settle(tester);

    expect(find.text('Quantity must be more than zero'), findsOneWidget);
    expect(await app.db.select(app.db.orders).get(), isEmpty);
    await app.dispose(tester);
  });

  testWidgets('warns live when the order costs more than the balance', (tester) async {
    final app = await TestApp.pump(tester, at: '/trade/TCS');

    await tester.enterText(quantity, '1000');
    await app.settle(tester);

    expect(find.textContaining('Insufficient balance'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('estimated value follows the live price', (tester) async {
    final app = await TestApp.pump(tester, at: '/trade/TCS');

    await tester.enterText(quantity, '10');
    await app.settle(tester);
    expect(find.text('₹41,000.00'), findsOneWidget);

    app.feed.emit(Tick(symbol: 'TCS', price: Money.rupees('4200'), at: DateTime(2026)));
    await app.settle(tester);
    expect(find.text('₹42,000.00'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('a double tap places one order and shows the confirmation', (tester) async {
    final app = await TestApp.pump(tester, at: '/trade/TCS');

    await tester.enterText(quantity, '2');
    await tester.tap(submit);
    await tester.tap(submit, warnIfMissed: false);
    await app.settle(tester);

    final orders = await app.db.select(app.db.orders).get();
    expect(orders, hasLength(1));
    expect(orders.single.valuePaise, Money.rupees('8200').paise);
    expect(find.text('Bought 2 TCS'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('sell shows the average buy price and the P&L on the sale', (tester) async {
    final app = await TestApp.pump(tester, at: '/trade/TCS');

    await tester.enterText(quantity, '2');
    await tester.tap(submit);
    await app.settle(tester);

    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/trade/TCS?side=sell');
    await app.settle(tester);
    expect(find.text('Avg buy price'), findsOneWidget);
    expect(find.text('₹4,100.00'), findsWidgets);

    app.feed.emit(Tick(symbol: 'TCS', price: Money.rupees('4200'), at: DateTime(2026)));
    await tester.enterText(quantity, '1');
    await app.settle(tester);
    expect(find.text('P&L on this sale'), findsOneWidget);
    expect(find.textContaining('+₹100.00'), findsWidgets);
    await app.dispose(tester);
  });
}
