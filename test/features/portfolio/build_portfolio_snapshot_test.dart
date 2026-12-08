import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/money/money.dart';
import 'package:trade_app/features/portfolio/domain/build_portfolio_snapshot.dart';
import 'package:trade_app/features/portfolio/domain/holding.dart';
import 'package:trade_app/features/portfolio/domain/holdings_sort.dart';

void main() {
  const build = BuildPortfolioSnapshot();

  Holding holding(String symbol, int quantity, String invested) =>
      Holding(symbol: symbol, quantity: quantity, invested: Money.rupees(invested));

  // TCS: 10 @ 100 → 110: value 1,100, P&L +100
  // INFY: 4 @ 500 → 450: value 1,800, P&L −200
  // SBIN: 20 @ 50 → 60: value 1,200, P&L +200
  final holdings = [holding('TCS', 10, '1000'), holding('INFY', 4, '2000'), holding('SBIN', 20, '1000')];
  final prices = {'TCS': Money.rupees('110'), 'INFY': Money.rupees('450'), 'SBIN': Money.rupees('60')};

  test('no holdings gives the empty snapshot', () {
    final snapshot = build(holdings: const [], priceOf: (_) => null, sort: HoldingsSort.pnl);

    expect(snapshot.isEmpty, isTrue);
    expect(snapshot.summary.currentValue, Money.zero);
    expect(snapshot.summary.pnlBps, 0);
  });

  test('values each line at the live price', () {
    final snapshot = build(holdings: holdings, priceOf: (s) => prices[s], sort: HoldingsSort.symbol);
    final tcs = snapshot.lineFor('TCS')!;

    expect(tcs.currentValue, Money.rupees('1100'));
    expect(tcs.pnl, Money.rupees('100'));
    expect(tcs.pnlBps, 1000);
    expect(tcs.averageCost, Money.rupees('100'));
  });

  test('the summary is exactly the sum of the lines', () {
    final snapshot = build(holdings: holdings, priceOf: (s) => prices[s], sort: HoldingsSort.pnl);
    final lines = snapshot.lines;

    expect(snapshot.summary.invested, lines.fold(Money.zero, (sum, l) => sum + l.invested));
    expect(snapshot.summary.currentValue, lines.fold(Money.zero, (sum, l) => sum + l.currentValue));
    expect(snapshot.summary.pnl, Money.rupees('100'));
    expect(snapshot.summary.holdingsCount, 3);
  });

  test('a holding with no live price is valued at cost, not dropped', () {
    final snapshot = build(holdings: holdings, priceOf: (s) => s == 'INFY' ? null : prices[s], sort: HoldingsSort.pnl);

    expect(snapshot.lines, hasLength(3));
    expect(snapshot.lineFor('INFY')!.pnl, Money.zero);
  });

  test('sorts by P&L (highest first), symbol, or value (largest first)', () {
    List<String> order(HoldingsSort sort) => build(holdings: holdings, priceOf: (s) => prices[s], sort: sort).symbols;

    expect(HoldingsSort.defaultSort, HoldingsSort.pnl);
    expect(order(HoldingsSort.pnl), ['SBIN', 'TCS', 'INFY']);
    expect(order(HoldingsSort.symbol), ['INFY', 'SBIN', 'TCS']);
    expect(order(HoldingsSort.value), ['INFY', 'SBIN', 'TCS']);
  });

  test('ties fall back to symbol so the order is stable', () {
    final tied = [holding('TCS', 1, '100'), holding('ITC', 1, '100')];
    final snapshot = build(holdings: tied, priceOf: (_) => Money.rupees('100'), sort: HoldingsSort.pnl);

    expect(snapshot.symbols, ['ITC', 'TCS']);
  });
}
