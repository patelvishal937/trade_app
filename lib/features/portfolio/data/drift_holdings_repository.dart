import '../../../core/database/app_database.dart';
import '../../../core/money/money.dart';
import '../domain/holding.dart';
import '../domain/holdings_repository.dart';

class DriftHoldingsRepository implements HoldingsRepository {
  DriftHoldingsRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Holding>> watchHoldings() {
    return _db.select(_db.holdings).watch().map((rows) => rows.map(_toHolding).toList(growable: false));
  }

  @override
  Future<Holding?> holdingOf(String symbol) async {
    final row = await (_db.select(_db.holdings)..where((h) => h.symbol.equals(symbol))).getSingleOrNull();
    return row == null ? null : _toHolding(row);
  }

  static Holding _toHolding(HoldingRow row) =>
      Holding(symbol: row.symbol, quantity: row.quantity, invested: Money.paise(row.investedPaise));
}
