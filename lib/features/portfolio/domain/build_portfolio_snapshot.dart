import '../../../core/money/money.dart';
import 'holding.dart';
import 'holdings_sort.dart';
import 'portfolio_snapshot.dart';

/// Values every holding at the live price, sorts the lines and totals them.
///
/// A use case because it holds the valuation rules: a holding with no live
/// price is valued at its average cost (zero P&L) rather than dropped, so the
/// summary never disagrees with the list.
class BuildPortfolioSnapshot {
  const BuildPortfolioSnapshot();

  PortfolioSnapshot call({
    required List<Holding> holdings,
    required Money? Function(String symbol) priceOf,
    required HoldingsSort sort,
  }) {
    if (holdings.isEmpty) return PortfolioSnapshot.empty;

    final lines = [
      for (final holding in holdings)
        HoldingLine(
          symbol: holding.symbol,
          quantity: holding.quantity,
          invested: holding.invested,
          ltp: priceOf(holding.symbol) ?? holding.averageCost,
        ),
    ]..sort(sort.compare);

    var invested = Money.zero;
    var currentValue = Money.zero;
    for (final line in lines) {
      invested += line.invested;
      currentValue += line.currentValue;
    }

    return PortfolioSnapshot(
      lines: lines,
      summary: PortfolioSummary(invested: invested, currentValue: currentValue, holdingsCount: lines.length),
    );
  }
}
