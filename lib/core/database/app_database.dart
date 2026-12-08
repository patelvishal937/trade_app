import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Watchlists, WatchlistItems, Wallet, Holdings, Orders, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'trade_app'));

  static const int initialBalancePaise = 100000000;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(wallet).insert(WalletCompanion.insert(id: const Value(1), balancePaise: initialBalancePaise));
      await _seedStarterWatchlist();
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static const String starterWatchlistName = 'My watchlist';
  static const List<String> starterSymbols = ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'ICICIBANK'];

  Future<void> _seedStarterWatchlist() async {
    final id = await into(watchlists).insert(
      WatchlistsCompanion.insert(
        name: starterWatchlistName,
        nameKey: starterWatchlistName.toLowerCase(),
        createdAt: DateTime.now(),
      ),
    );
    for (final (position, symbol) in starterSymbols.indexed) {
      await into(
        watchlistItems,
      ).insert(WatchlistItemsCompanion.insert(watchlistId: id, symbol: symbol, position: position));
    }
  }
}
