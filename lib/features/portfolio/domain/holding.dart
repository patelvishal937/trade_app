import '../../../core/money/money.dart';

final class Holding {
  const Holding({required this.symbol, required this.quantity, required this.invested});

  final String symbol;
  final int quantity;
  final Money invested;

  Money get averageCost => invested.dividedBy(quantity);

  @override
  bool operator ==(Object other) =>
      other is Holding && other.symbol == symbol && other.quantity == quantity && other.invested == invested;

  @override
  int get hashCode => Object.hash(symbol, quantity, invested);

  @override
  String toString() => 'Holding($symbol × $quantity, ${invested.paise}p)';
}
