import '../../../core/money/money.dart';
import 'holding.dart';
import 'holdings_sort.dart';
import 'portfolio_snapshot.dart';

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
