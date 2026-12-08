import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/database/app_database.dart';
import 'package:trade_app/features/watchlist/data/drift_watchlist_repository.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('opens on the starter watchlist', (tester) async {
    final app = await TestApp.pump(tester, at: '/watchlists');

    expect(find.text(AppDatabase.starterWatchlistName), findsOneWidget);
    for (final symbol in AppDatabase.starterSymbols) {
      expect(find.text(symbol), findsOneWidget);
    }
    await app.dispose(tester);
  });

  testWidgets('swipe removes a stock, Undo puts it back in place', (tester) async {
    final app = await TestApp.pump(tester, at: '/watchlists');
    Future<List<String>> saved() async => (await DriftWatchlistRepository(app.db).getAll()).single.symbols;

    await tester.drag(find.text('TCS'), const Offset(-500, 0));
    await app.settle(tester);
    expect(find.text('TCS'), findsNothing);
    expect(await saved(), ['RELIANCE', 'INFY', 'HDFCBANK', 'ICICIBANK']);

    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Undo'));
    await app.settle(tester);
    expect(await saved(), AppDatabase.starterSymbols);
    await app.dispose(tester);
  });

  testWidgets('a duplicate name is rejected inside the dialog', (tester) async {
    final app = await TestApp.pump(tester, at: '/watchlists');

    await tester.tap(find.text('New'));
    await app.settle(tester);
    await tester.enterText(find.byType(TextField), 'my WATCHLIST');
    await tester.tap(find.text('Create'));
    await app.settle(tester);

    expect(find.text('You already have a watchlist called "my WATCHLIST"'), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('Edit mode shows remove buttons and can delete the list', (tester) async {
    final app = await TestApp.pump(tester, at: '/watchlists');
    Future<List<String>> saved() async => (await DriftWatchlistRepository(app.db).getAll()).single.symbols;

    await tester.tap(find.byKey(const ValueKey('edit-watchlist')));
    await app.settle(tester);
    await tester.tap(find.byKey(const ValueKey('remove-INFY')));
    await app.settle(tester);
    expect(await saved(), ['RELIANCE', 'TCS', 'HDFCBANK', 'ICICIBANK']);
    await tester.pump(const Duration(seconds: 5));
    await app.settle(tester);

    await tester.tap(find.byKey(const ValueKey('delete-watchlist')));
    await app.settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await app.settle(tester);
    expect(await DriftWatchlistRepository(app.db).getAll(), isEmpty);
    expect(find.text('No watchlists yet'), findsOneWidget);
    await app.dispose(tester);
  });
}
