import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/database/app_database.dart';
import 'package:trade_app/core/error/failure.dart';
import 'package:trade_app/core/error/result.dart';
import 'package:trade_app/core/money/money.dart';
import 'package:trade_app/features/portfolio/data/drift_holdings_repository.dart';
import 'package:trade_app/features/trading/data/drift_trade_ledger.dart';
import 'package:trade_app/features/trading/data/drift_trading_repositories.dart';
import 'package:trade_app/features/trading/domain/order.dart';

import '../../support/test_database.dart';

void main() {
  late AppDatabase db;
  late DriftTradeLedger ledger;
  late DriftWalletRepository wallet;
  late DriftHoldingsRepository holdings;
  late DriftOrderRepository orders;

  setUp(() {
    db = openTestDatabase();
    ledger = DriftTradeLedger(db);
    wallet = DriftWalletRepository(db);
    holdings = DriftHoldingsRepository(db);
    orders = DriftOrderRepository(db);
  });

  tearDown(() => db.close());

  Future<Result<ExecutedOrder>> trade(OrderSide side, String symbol, int qty, String price) =>
      ledger.execute(OrderRequest(symbol: symbol, side: side, quantity: qty), Money.rupees(price));

  test('wallet starts at ₹10,00,000', () async {
    expect(await wallet.balance(), Money.rupees('1000000'));
  });

  test('buy deducts qty × price and creates a holding', () async {
    final result = await trade(OrderSide.buy, 'TCS', 3, '4100.05');

    expect(result.isOk, isTrue);
    expect(await wallet.balance(), Money.rupees('987699.85'));
    final holding = (await holdings.holdingOf('TCS'))!;
    expect(holding.quantity, 3);
    expect(holding.invested, Money.rupees('12300.15'));
    expect(holding.averageCost, Money.rupees('4100.05'));
  });

  test('a second buy updates quantity and average cost', () async {
    await trade(OrderSide.buy, 'INFY', 10, '1850');
    await trade(OrderSide.buy, 'INFY', 5, '1900');

    final holding = (await holdings.holdingOf('INFY'))!;
    expect(holding.quantity, 15);
    expect(holding.invested, Money.rupees('28000'));
    // 28000 / 15 = 1866.666… → ₹1,866.67
    expect(holding.averageCost, Money.rupees('1866.67'));
  });

  test('partial sell releases proportional cost and books realised P&L', () async {
    await trade(OrderSide.buy, 'ITC', 3, '470');
    final result = await trade(OrderSide.sell, 'ITC', 1, '480');

    final executed = result.valueOrNull!;
    expect(executed.quantityHeldAfter, 2);
    expect(executed.order.realisedPnl, Money.rupees('10'));
    final holding = (await holdings.holdingOf('ITC'))!;
    expect(holding.quantity, 2);
    expect(holding.invested, Money.rupees('940'));
    // 10,00,000 − 1,410 (buy 3 × 470) + 480 (sell 1 × 480)
    expect(await wallet.balance(), Money.rupees('999070'));
  });

  test('selling the whole position removes the holding', () async {
    await trade(OrderSide.buy, 'SBIN', 4, '820');
    await trade(OrderSide.sell, 'SBIN', 4, '815.50');

    expect(await holdings.holdingOf('SBIN'), isNull);
    expect(await wallet.balance(), Money.rupees('999982'));
  });

  test('buy beyond balance fails and changes nothing', () async {
    final result = await trade(OrderSide.buy, 'LT', 300, '3600');

    expect(result.failureOrNull, isA<InsufficientFundsFailure>());
    expect(await wallet.balance(), Money.rupees('1000000'));
    expect(await holdings.holdingOf('LT'), isNull);
    expect(await orders.watchOrders().first, isEmpty);
  });

  test('selling more than held fails and changes nothing', () async {
    await trade(OrderSide.buy, 'AXISBANK', 2, '1150');
    final result = await trade(OrderSide.sell, 'AXISBANK', 3, '1150');

    expect(result.failureOrNull, isA<InsufficientHoldingFailure>());
    expect((await holdings.holdingOf('AXISBANK'))!.quantity, 2);
  });

  test('selling a stock not held fails', () async {
    final result = await trade(OrderSide.sell, 'HDFCBANK', 1, '1700');
    expect(result.failureOrNull, isA<InsufficientHoldingFailure>());
  });

  test('orders are recorded newest first', () async {
    await trade(OrderSide.buy, 'TCS', 1, '4100');
    await trade(OrderSide.buy, 'INFY', 1, '1850');

    final history = await orders.watchOrders().first;
    expect(history.map((o) => o.symbol), ['INFY', 'TCS']);
    expect(history.first.value, Money.rupees('1850'));
  });
}
