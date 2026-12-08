import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/error/failure.dart';
import 'package:trade_app/core/error/result.dart';
import 'package:trade_app/core/money/money.dart';
import 'package:trade_app/features/portfolio/domain/holding.dart';
import 'package:trade_app/features/portfolio/domain/holdings_repository.dart';
import 'package:trade_app/features/trading/domain/order.dart';
import 'package:trade_app/features/trading/domain/place_order.dart';
import 'package:trade_app/features/trading/domain/trading_repositories.dart';

class _FakeLedger implements TradeLedger {
  final List<(OrderRequest, Money)> calls = [];

  @override
  Future<Result<ExecutedOrder>> execute(OrderRequest request, Money price) async {
    calls.add((request, price));
    final value = price.times(request.quantity);
    return Ok(
      ExecutedOrder(
        order: Order(
          id: calls.length,
          symbol: request.symbol,
          side: request.side,
          quantity: request.quantity,
          price: price,
          value: value,
          realisedPnl: null,
          createdAt: DateTime(2026),
        ),
        balanceAfter: Money.zero,
        quantityHeldAfter: request.quantity,
      ),
    );
  }
}

class _FakeWallet implements WalletRepository {
  _FakeWallet(this.cash);

  final Money cash;

  @override
  Future<Money> balance() async => cash;

  @override
  Stream<Money> watchBalance() => Stream.value(cash);
}

class _FakeHoldings implements HoldingsRepository {
  _FakeHoldings([this.holdings = const []]);

  final List<Holding> holdings;

  @override
  Future<Holding?> holdingOf(String symbol) async => holdings.where((h) => h.symbol == symbol).firstOrNull;

  @override
  Stream<List<Holding>> watchHoldings() => Stream.value(holdings);
}

void main() {
  late _FakeLedger ledger;

  PlaceOrder build({Money? cash, List<Holding> holdings = const [], CurrentPrice? price}) {
    return PlaceOrder(
      ledger: ledger,
      wallet: _FakeWallet(cash ?? Money.rupees('100000')),
      holdings: _FakeHoldings(holdings),
      currentPrice: price ?? (_) => Money.rupees('100'),
    );
  }

  setUp(() => ledger = _FakeLedger());

  test('a valid buy reaches the ledger at the current price', () async {
    final result = await build()(symbol: 'TCS', side: OrderSide.buy, quantityText: '10');

    expect(result.isOk, isTrue);
    expect(ledger.calls, hasLength(1));
    final (request, price) = ledger.calls.single;
    expect(request.symbol, 'TCS');
    expect(request.quantity, 10);
    expect(price, Money.rupees('100'));
  });

  test('reads the price exactly once, so value and fill price agree', () async {
    var reads = 0;
    final prices = [Money.rupees('100'), Money.rupees('105')];
    final placeOrder = build(price: (_) => prices[reads++]);

    await placeOrder(symbol: 'TCS', side: OrderSide.buy, quantityText: '2');

    expect(reads, 1);
    expect(ledger.calls.single.$2, Money.rupees('100'));
  });

  test('rejects an invalid quantity without touching the ledger', () async {
    for (final text in ['', '0', '-3', '1.5', 'abc', '2000000']) {
      final result = await build()(symbol: 'TCS', side: OrderSide.buy, quantityText: text);
      expect(result.failureOrNull, isA<ValidationFailure>(), reason: 'input "$text"');
    }
    expect(ledger.calls, isEmpty);
  });

  test('rejects an order when there is no live price', () async {
    final result = await build(price: (_) => null)(symbol: 'TCS', side: OrderSide.buy, quantityText: '1');

    expect(result.failureOrNull, isA<ValidationFailure>());
    expect(ledger.calls, isEmpty);
  });

  test('rejects a buy that costs more than the balance', () async {
    final result = await build(cash: Money.rupees('999'))(symbol: 'TCS', side: OrderSide.buy, quantityText: '10');

    expect(result.failureOrNull, isA<InsufficientFundsFailure>());
    expect(result.failureOrNull!.message, contains('₹1,000.00'));
    expect(ledger.calls, isEmpty);
  });

  test('a buy costing exactly the balance is allowed', () async {
    final result = await build(cash: Money.rupees('1000'))(symbol: 'TCS', side: OrderSide.buy, quantityText: '10');

    expect(result.isOk, isTrue);
  });

  test('rejects selling a stock that is not held', () async {
    final result = await build()(symbol: 'TCS', side: OrderSide.sell, quantityText: '1');

    expect(result.failureOrNull, isA<InsufficientHoldingFailure>());
    expect(result.failureOrNull!.message, "You don't hold TCS");
  });

  test('rejects selling more than is held, allows selling all of it', () async {
    final held = [Holding(symbol: 'TCS', quantity: 5, invested: Money.rupees('500'))];

    final tooMany = await build(holdings: held)(symbol: 'TCS', side: OrderSide.sell, quantityText: '6');
    expect(tooMany.failureOrNull!.message, 'You hold only 5 shares');

    final all = await build(holdings: held)(symbol: 'TCS', side: OrderSide.sell, quantityText: '5');
    expect(all.isOk, isTrue);
    expect(ledger.calls.single.$1.side, OrderSide.sell);
  });
}
