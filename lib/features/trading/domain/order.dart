import '../../../core/money/money.dart';

enum OrderSide {
  buy('Buy'),
  sell('Sell');

  const OrderSide(this.label);

  final String label;

  static OrderSide parse(String? value) => value == 'sell' ? sell : buy;
}

final class OrderRequest {
  const OrderRequest({required this.symbol, required this.side, required this.quantity});

  final String symbol;
  final OrderSide side;
  final int quantity;
}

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

  final Money price;

  final Money value;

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

final class ExecutedOrder {
  const ExecutedOrder({required this.order, required this.balanceAfter, required this.quantityHeldAfter});

  final Order order;
  final Money balanceAfter;
  final int quantityHeldAfter;
}
