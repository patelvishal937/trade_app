import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/money/money.dart';
import '../../portfolio/domain/holdings_repository.dart';
import 'order.dart';
import 'order_validator.dart';
import 'trading_repositories.dart';

/// Returns the last traded price of a symbol right now, or `null` if the
/// market has no price for it.
typedef CurrentPrice = Money? Function(String symbol);

/// Places a market order at the LTP of the moment it is called.
///
/// A use case because it carries the rules of trading and coordinates the
/// price feed, the wallet, holdings and the ledger.
class PlaceOrder {
  PlaceOrder({
    required TradeLedger ledger,
    required WalletRepository wallet,
    required HoldingsRepository holdings,
    required CurrentPrice currentPrice,
  })  : _ledger = ledger,
        _wallet = wallet,
        _holdings = holdings,
        _currentPrice = currentPrice;

  final TradeLedger _ledger;
  final WalletRepository _wallet;
  final HoldingsRepository _holdings;
  final CurrentPrice _currentPrice;

  Future<Result<ExecutedOrder>> call({
    required String symbol,
    required OrderSide side,
    required String quantityText,
  }) async {
    final Result<int> parsed = OrderValidator.parseQuantity(quantityText);
    final int quantity;
    switch (parsed) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        quantity = value;
    }

    // The order executes at the price of this instant, read once.
    final price = _currentPrice(symbol);
    if (price == null) return Err(ValidationFailure('No live price for $symbol'));

    final balance = await _wallet.balance();
    final held = (await _holdings.holdingOf(symbol))?.quantity ?? 0;
    final failure = OrderValidator.checkAffordable(
      side: side,
      symbol: symbol,
      quantity: quantity,
      price: price,
      balance: balance,
      heldQuantity: held,
    );
    if (failure != null) return Err(failure);

    return _ledger.execute(OrderRequest(symbol: symbol, side: side, quantity: quantity), price);
  }
}
