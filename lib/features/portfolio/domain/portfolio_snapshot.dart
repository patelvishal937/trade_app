import 'package:collection/collection.dart';

import '../../../core/money/money.dart';

/// One holding valued at the live price.
final class HoldingLine {
  const HoldingLine({required this.symbol, required this.quantity, required this.invested, required this.ltp});

  final String symbol;
  final int quantity;
  final Money invested;

  /// Last traded price used for this valuation.
  final Money ltp;

  Money get averageCost => invested.dividedBy(quantity);

  Money get currentValue => ltp.times(quantity);

  /// Unrealised profit or loss.
  Money get pnl => currentValue - invested;

  int get pnlBps => basisPoints(pnl, invested);

  @override
  bool operator ==(Object other) =>
      other is HoldingLine &&
      other.symbol == symbol &&
      other.quantity == quantity &&
      other.invested == invested &&
      other.ltp == ltp;

  @override
  int get hashCode => Object.hash(symbol, quantity, invested, ltp);
}

/// Totals across all holdings. Each total is the exact sum of the rows, so
/// the summary always agrees with what the list shows.
final class PortfolioSummary {
  const PortfolioSummary({required this.invested, required this.currentValue, required this.holdingsCount});

  static const PortfolioSummary empty = PortfolioSummary(
    invested: Money.zero,
    currentValue: Money.zero,
    holdingsCount: 0,
  );

  final Money invested;
  final Money currentValue;
  final int holdingsCount;

  Money get pnl => currentValue - invested;

  int get pnlBps => basisPoints(pnl, invested);

  @override
  bool operator ==(Object other) =>
      other is PortfolioSummary &&
      other.invested == invested &&
      other.currentValue == currentValue &&
      other.holdingsCount == holdingsCount;

  @override
  int get hashCode => Object.hash(invested, currentValue, holdingsCount);
}

/// The whole portfolio at one instant: sorted lines plus their totals.
final class PortfolioSnapshot {
  PortfolioSnapshot({required List<HoldingLine> lines, required this.summary}) : lines = List.unmodifiable(lines);

  static final PortfolioSnapshot empty = PortfolioSnapshot(lines: const [], summary: PortfolioSummary.empty);

  final List<HoldingLine> lines;
  final PortfolioSummary summary;

  bool get isEmpty => lines.isEmpty;

  List<String> get symbols => [for (final line in lines) line.symbol];

  HoldingLine? lineFor(String symbol) => lines.firstWhereOrNull((line) => line.symbol == symbol);

  @override
  bool operator ==(Object other) =>
      other is PortfolioSnapshot &&
      other.summary == summary &&
      const ListEquality<HoldingLine>().equals(other.lines, lines);

  @override
  int get hashCode => Object.hash(summary, const ListEquality<HoldingLine>().hash(lines));
}
