import '../../core/money/money.dart';
import 'tick.dart';

enum PriceDirection { up, down, flat }

final class Quote {
  const Quote({
    required this.symbol,
    required this.ltp,
    required this.previousClose,
    required this.direction,
    required this.updatedAt,
  });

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

  final Money ltp;
  final Money previousClose;
  final PriceDirection direction;
  final DateTime updatedAt;

  Money get change => ltp - previousClose;

  int get changeBps => basisPoints(change, previousClose);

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
