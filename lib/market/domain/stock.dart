/// A tradable instrument, identified by its exchange symbol.
final class Stock {
  const Stock({required this.symbol, required this.name});

  final String symbol;
  final String name;

  @override
  bool operator ==(Object other) => other is Stock && other.symbol == symbol && other.name == name;

  @override
  int get hashCode => Object.hash(symbol, name);

  @override
  String toString() => 'Stock($symbol)';
}
