import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/money/money.dart';
import '../domain/order.dart';
import '../domain/trading_repositories.dart';

class DriftWalletRepository implements WalletRepository {
  DriftWalletRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$WalletTable, WalletRow> get _query =>
      _db.select(_db.wallet)..where((w) => w.id.equals(1));

  @override
  Stream<Money> watchBalance() => _query.watchSingle().map((row) => Money.paise(row.balancePaise));

  @override
  Future<Money> balance() async => Money.paise((await _query.getSingle()).balancePaise);
}

class DriftOrderRepository implements OrderRepository {
  DriftOrderRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Order>> watchOrders() {
    final query = _db.select(_db.orders)
      ..orderBy([(o) => OrderingTerm.desc(o.createdAt), (o) => OrderingTerm.desc(o.id)]);
    return query.watch().map((rows) => rows.map(_toOrder).toList(growable: false));
  }

  static Order _toOrder(OrderRow row) => Order(
        id: row.id,
        symbol: row.symbol,
        side: OrderSide.parse(row.side),
        quantity: row.quantity,
        price: Money.paise(row.pricePaise),
        value: Money.paise(row.valuePaise),
        realisedPnl: row.realisedPnlPaise == null ? null : Money.paise(row.realisedPnlPaise!),
        createdAt: row.createdAt,
      );
}
