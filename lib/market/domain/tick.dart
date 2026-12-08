import '../../core/money/money.dart';

/// One trade print from a market feed: a new last traded price for a symbol.
final class Tick {
  const Tick({required this.symbol, required this.price, required this.at});

  final String symbol;
  final Money price;
  final DateTime at;

  @override
  bool operator ==(Object other) =>
      other is Tick && other.symbol == symbol && other.price == price && other.at == at;

  @override
  int get hashCode => Object.hash(symbol, price, at);

  @override
  String toString() => 'Tick($symbol @ ${price.paise}p)';
}
