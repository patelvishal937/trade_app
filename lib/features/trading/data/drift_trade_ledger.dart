import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/money/money.dart';
import '../domain/order.dart';
import '../domain/order_validator.dart';
import '../domain/trading_repositories.dart';

/// Applies orders inside one SQLite transaction.
///
/// Balance and held quantity are re-read and re-checked inside the
/// transaction, so two orders submitted back to back can never overspend.
class DriftTradeLedger implements TradeLedger {
  DriftTradeLedger(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<Result<ExecutedOrder>> execute(OrderRequest request, Money price) async {
    try {
      return await _db.transaction(() => _apply(request, price));
    } on Exception catch (error) {
      return Err(StorageFailure("Your order couldn't be saved. Nothing was charged.", error));
    }
  }

  Future<Result<ExecutedOrder>> _apply(OrderRequest request, Money price) async {
    final walletRow = await (_db.select(_db.wallet)..where((w) => w.id.equals(1))).getSingle();
    final holdingRow = await (_db.select(
      _db.holdings,
    )..where((h) => h.symbol.equals(request.symbol))).getSingleOrNull();

    final balance = Money.paise(walletRow.balancePaise);
    final held = holdingRow?.quantity ?? 0;
    final invested = Money.paise(holdingRow?.investedPaise ?? 0);

    final failure = OrderValidator.checkAffordable(
      side: request.side,
      symbol: request.symbol,
      quantity: request.quantity,
      price: price,
      balance: balance,
      heldQuantity: held,
    );
    if (failure != null) return Err(failure);

    final value = price.times(request.quantity);
    final Money balanceAfter;
    final int heldAfter;
    Money? realisedPnl;

    switch (request.side) {
      case OrderSide.buy:
        balanceAfter = balance - value;
        heldAfter = held + request.quantity;
        await _db
            .into(_db.holdings)
            .insertOnConflictUpdate(
              HoldingsCompanion.insert(
                symbol: request.symbol,
                quantity: heldAfter,
                investedPaise: (invested + value).paise,
              ),
            );
      case OrderSide.sell:
        balanceAfter = balance + value;
        heldAfter = held - request.quantity;
        // Release the sold shares' share of the cost; all of it on a full exit.
        final released = heldAfter == 0 ? invested : invested.proportion(request.quantity, held);
        realisedPnl = value - released;
        final holdingQuery = _db.delete(_db.holdings)..where((h) => h.symbol.equals(request.symbol));
        if (heldAfter == 0) {
          await holdingQuery.go();
        } else {
          await (_db.update(_db.holdings)..where((h) => h.symbol.equals(request.symbol))).write(
            HoldingsCompanion(quantity: Value(heldAfter), investedPaise: Value((invested - released).paise)),
          );
        }
    }

    await (_db.update(
      _db.wallet,
    )..where((w) => w.id.equals(1))).write(WalletCompanion(balancePaise: Value(balanceAfter.paise)));

    final createdAt = _clock();
    final id = await _db
        .into(_db.orders)
        .insert(
          OrdersCompanion.insert(
            symbol: request.symbol,
            side: request.side.name,
            quantity: request.quantity,
            pricePaise: price.paise,
            valuePaise: value.paise,
            realisedPnlPaise: Value(realisedPnl?.paise),
            createdAt: createdAt,
          ),
        );

    return Ok(
      ExecutedOrder(
        order: Order(
          id: id,
          symbol: request.symbol,
          side: request.side,
          quantity: request.quantity,
          price: price,
          value: value,
          realisedPnl: realisedPnl,
          createdAt: createdAt,
        ),
        balanceAfter: balanceAfter,
        quantityHeldAfter: heldAfter,
      ),
    );
  }
}
