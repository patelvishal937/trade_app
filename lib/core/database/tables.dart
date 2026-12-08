// drift column checks reference their own getter (`quantity.isBiggerThanValue(0)`),
// which is the documented drift idiom, not accidental recursion.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

// Every table of the app lives here so the whole schema reads in one place.
// Money columns hold integer paise; row classes are suffixed `Row` so they
// never clash with the domain entities of the same name.

@DataClassName('WatchlistRow')
class Watchlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 30)();

  /// Lower-cased name, unique, so "Tech" and "tech" cannot both exist.
  TextColumn get nameKey => text().unique()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('WatchlistItemRow')
class WatchlistItems extends Table {
  IntColumn get watchlistId => integer().references(Watchlists, #id, onDelete: KeyAction.cascade)();
  TextColumn get symbol => text()();

  /// Display order within the watchlist, 0-based.
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {watchlistId, symbol};
}

/// Single-row table (id = 1) holding the cash balance.
@DataClassName('WalletRow')
class Wallet extends Table {
  IntColumn get id => integer().check(id.equals(1))();
  IntColumn get balancePaise => integer().check(balancePaise.isBiggerOrEqualValue(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('HoldingRow')
class Holdings extends Table {
  TextColumn get symbol => text()();
  IntColumn get quantity => integer().check(quantity.isBiggerThanValue(0))();

  /// Total cost of the shares still held. Average cost is derived from it.
  IntColumn get investedPaise => integer().check(investedPaise.isBiggerOrEqualValue(0))();

  @override
  Set<Column<Object>> get primaryKey => {symbol};
}

@DataClassName('OrderRow')
class Orders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get symbol => text()();

  /// `buy` or `sell`.
  TextColumn get side => text()();
  IntColumn get quantity => integer().check(quantity.isBiggerThanValue(0))();
  IntColumn get pricePaise => integer()();
  IntColumn get valuePaise => integer()();

  /// Profit or loss booked by a sell; null for buys.
  IntColumn get realisedPnlPaise => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('AppSettingRow')
class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
