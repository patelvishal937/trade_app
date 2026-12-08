import '../../core/money/money.dart';
import 'tick.dart';

/// Which way the last tick moved the price. Drives the flash colour.
enum PriceDirection { up, down, flat }

/// The current market state of one symbol, as every screen displays it.
///
/// Equality covers every field, including [updatedAt]: Riverpod uses `==` to
/// decide whether listeners must rebuild, so a new tick is always a new value
/// and an unrelated symbol's tick never is.
final class Quote {
  const Quote({
    required this.symbol,
    required this.ltp,
    required this.previousClose,
    required this.direction,
    required this.updatedAt,
  });

  /// The quote before any tick: last price equals the previous close.
  factory Quote.initial({required String symbol, required Money previousClose, required DateTime at}) {
    return Quote(
      symbol: symbol,
      ltp: previousClose,
      previousClose: previousClose,
      direction: PriceDirection.flat,
      updatedAt: at,
    );
  }

  final String symbol;

  /// Last traded price.
  final Money ltp;
  final Money previousClose;
  final PriceDirection direction;
  final DateTime updatedAt;

  /// Absolute change from the previous close.
  Money get change => ltp - previousClose;

  /// Change from the previous close in basis points (42 = 0.42%).
  int get changeBps => basisPoints(change, previousClose);

  /// The quote after [tick] is applied.
  Quote next(Tick tick) {
    final direction = tick.price > ltp
        ? PriceDirection.up
        : (tick.price < ltp ? PriceDirection.down : PriceDirection.flat);
    return Quote(
      symbol: symbol,
      ltp: tick.price,
      previousClose: previousClose,
      direction: direction,
      updatedAt: tick.at,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Quote &&
      other.symbol == symbol &&
      other.ltp == ltp &&
      other.previousClose == previousClose &&
      other.direction == direction &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(symbol, ltp, previousClose, direction, updatedAt);

  @override
  String toString() => 'Quote($symbol ${ltp.paise}p $direction)';
}
