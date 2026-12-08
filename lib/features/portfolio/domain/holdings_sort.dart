import 'portfolio_snapshot.dart';

/// How the holdings list is ordered. Ties always fall back to symbol, so the
/// order is stable when two rows have the same value.
enum HoldingsSort {
  pnl('P&L', 'Highest P&L first'),
  symbol('Symbol', 'A to Z'),
  value('Value', 'Largest value first');

  const HoldingsSort(this.label, this.description);

  final String label;
  final String description;

  static const HoldingsSort defaultSort = pnl;

  int compare(HoldingLine a, HoldingLine b) {
    final primary = switch (this) {
      pnl => b.pnl.compareTo(a.pnl),
      symbol => 0,
      value => b.currentValue.compareTo(a.currentValue),
    };
    return primary != 0 ? primary : a.symbol.compareTo(b.symbol);
  }
}
