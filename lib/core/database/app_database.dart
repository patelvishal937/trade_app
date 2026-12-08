import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// The app's single SQLite database.
@DriftDatabase(tables: [Watchlists, WatchlistItems, Wallet, Holdings, Orders, AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the on-device database file.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'trade_app'));

  /// Starting cash: ₹10,00,000.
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

  /// A first launch opens on a populated watchlist rather than an empty one.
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
