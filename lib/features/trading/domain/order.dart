import '../../../core/money/money.dart';

enum OrderSide {
  buy('Buy'),
  sell('Sell');

  const OrderSide(this.label);

  final String label;

  /// Parses the stored or routed name, defaulting to [buy].
  static OrderSide parse(String? value) => value == 'sell' ? sell : buy;
}

/// What the user asked to trade. Market orders only for now; limit and
/// stop-loss orders would turn this into a sealed family of request types.
final class OrderRequest {
  const OrderRequest({required this.symbol, required this.side, required this.quantity});

  final String symbol;
  final OrderSide side;
  final int quantity;
}

/// A filled order as recorded in history.
final class Order {
  const Order({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.value,
    required this.realisedPnl,
    required this.createdAt,
  });

  final int id;
  final String symbol;
  final OrderSide side;
  final int quantity;

  /// Execution price per share: the LTP at the moment of submission.
  final Money price;

  /// quantity × price.
  final Money value;

  /// Profit or loss booked by a sell; `null` for buys.
  final Money? realisedPnl;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      other is Order &&
      other.id == id &&
      other.symbol == symbol &&
      other.side == side &&
      other.quantity == quantity &&
      other.price == price &&
      other.value == value &&
      other.realisedPnl == realisedPnl &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, symbol, side, quantity, price, value, realisedPnl, createdAt);
}

/// The result of a successful order, for the confirmation screen.
final class ExecutedOrder {
  const ExecutedOrder({required this.order, required this.balanceAfter, required this.quantityHeldAfter});

  final Order order;
  final Money balanceAfter;
  final int quantityHeldAfter;
}
