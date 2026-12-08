import '../../../core/error/result.dart';
import '../../../core/money/money.dart';
import 'order.dart';

/// Read access to the cash balance.
abstract interface class WalletRepository {
  Stream<Money> watchBalance();

  Future<Money> balance();
}

/// Read access to order history, newest first.
abstract interface class OrderRepository {
  Stream<List<Order>> watchOrders();
}

/// The only writer of cash, holdings and orders.
///
/// [execute] applies an order atomically: the cash movement, the holding
/// change and the order record either all happen or none do.
abstract interface class TradeLedger {
  Future<Result<ExecutedOrder>> execute(OrderRequest request, Money price);
}
