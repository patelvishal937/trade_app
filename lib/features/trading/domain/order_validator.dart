import '../../../core/error/failure.dart';
import '../../../core/error/result.dart';
import '../../../core/money/money.dart';
import '../../../core/money/money_format.dart';
import 'order.dart';

abstract final class OrderValidator {
  static const int maxQuantity = 1000000;

  static Result<int> parseQuantity(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return const Err(ValidationFailure('Enter a quantity'));
    if (text.startsWith('-')) return const Err(ValidationFailure('Quantity must be more than zero'));
    if (text.contains('.') || text.contains(',')) {
      return const Err(ValidationFailure('Quantity must be a whole number'));
    }
    final quantity = int.tryParse(text);
    if (quantity == null) return const Err(ValidationFailure('Enter a valid number'));
    if (quantity <= 0) return const Err(ValidationFailure('Quantity must be more than zero'));
    if (quantity > maxQuantity) {
      return Err(ValidationFailure('Maximum ${MoneyFormat.quantity(maxQuantity)} shares per order'));
    }
    return Ok(quantity);
  }

  static Failure? checkAffordable({
    required OrderSide side,
    required String symbol,
    required int quantity,
    required Money price,
    required Money balance,
    required int heldQuantity,
  }) {
    switch (side) {
      case OrderSide.buy:
        final value = price.times(quantity);
        if (value > balance) {
          return InsufficientFundsFailure(
            'Insufficient balance: need ${MoneyFormat.rupees(value)}, available ${MoneyFormat.rupees(balance)}',
          );
        }
        return null;
      case OrderSide.sell:
        if (heldQuantity == 0) return InsufficientHoldingFailure("You don't hold $symbol");
        if (quantity > heldQuantity) {
          final noun = heldQuantity == 1 ? 'share' : 'shares';
          return InsufficientHoldingFailure('You hold only ${MoneyFormat.quantity(heldQuantity)} $noun');
        }
        return null;
    }
  }
}
