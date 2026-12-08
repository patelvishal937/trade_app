import '../../../core/money/money.dart';

/// Shares of one symbol currently held.
///
/// Stores total [invested] money rather than an average price, so repeated
/// buys never accumulate rounding error. Average cost is derived on demand.
final class Holding {
  const Holding({required this.symbol, required this.quantity, required this.invested});

  final String symbol;
  final int quantity;
  final Money invested;

  /// Average cost per share, rounded to the paisa for display.
  Money get averageCost => invested.dividedBy(quantity);

  @override
  bool operator ==(Object other) =>
      other is Holding && other.symbol == symbol && other.quantity == quantity && other.invested == invested;

  @override
  int get hashCode => Object.hash(symbol, quantity, invested);

  @override
  String toString() => 'Holding($symbol × $quantity, ${invested.paise}p)';
}
