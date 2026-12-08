import 'package:collection/collection.dart';

/// A named, ordered list of symbols.
final class Watchlist {
  Watchlist({required this.id, required this.name, required List<String> symbols})
      : symbols = List.unmodifiable(symbols);

  final int id;
  final String name;

  /// Symbols in display order.
  final List<String> symbols;

  bool get isEmpty => symbols.isEmpty;

  static const _listEquality = ListEquality<String>();

  @override
  bool operator ==(Object other) =>
      other is Watchlist && other.id == id && other.name == name && _listEquality.equals(other.symbols, symbols);

  @override
  int get hashCode => Object.hash(id, name, _listEquality.hash(symbols));

  @override
  String toString() => 'Watchlist($id, $name, $symbols)';
}
