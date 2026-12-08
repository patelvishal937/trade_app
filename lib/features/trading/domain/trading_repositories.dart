import '../../../core/error/result.dart';
import '../../../core/money/money.dart';
import 'order.dart';

abstract interface class WalletRepository {
  Stream<Money> watchBalance();

  Future<Money> balance();
}

abstract interface class OrderRepository {
  Stream<List<Order>> watchOrders();
}

abstract interface class TradeLedger {
  Future<Result<ExecutedOrder>> execute(OrderRequest request, Money price);
}
