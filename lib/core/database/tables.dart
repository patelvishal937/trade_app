// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';

@DataClassName('WatchlistRow')
class Watchlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 30)();

  TextColumn get nameKey => text().unique()();
  DateTimeColumn get createdAt => dateTime()();
}

@DataClassName('WatchlistItemRow')
class WatchlistItems extends Table {
  IntColumn get watchlistId => integer().references(Watchlists, #id, onDelete: KeyAction.cascade)();
  TextColumn get symbol => text()();

  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {watchlistId, symbol};
}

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

  IntColumn get investedPaise => integer().check(investedPaise.isBiggerOrEqualValue(0))();

  @override
  Set<Column<Object>> get primaryKey => {symbol};
}

@DataClassName('OrderRow')
class Orders extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get symbol => text()();

  TextColumn get side => text()();
  IntColumn get quantity => integer().check(quantity.isBiggerThanValue(0))();
  IntColumn get pricePaise => integer()();
  IntColumn get valuePaise => integer()();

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
