import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/error/failure.dart';
import 'package:trade_app/core/money/money.dart';
import 'package:trade_app/features/trading/domain/order.dart';
import 'package:trade_app/features/trading/domain/order_validator.dart';

void main() {
  group('parseQuantity', () {
    test('accepts whole positive numbers', () {
      expect(OrderValidator.parseQuantity('10').valueOrNull, 10);
      expect(OrderValidator.parseQuantity(' 7 ').valueOrNull, 7);
    });

    for (final (input, message) in [
      ('', 'Enter a quantity'),
      ('0', 'Quantity must be more than zero'),
      ('-1', 'Quantity must be more than zero'),
      ('1.5', 'Quantity must be a whole number'),
      ('abc', 'Enter a valid number'),
      ('1000001', 'Maximum 10,00,000 shares per order'),
    ]) {
      test('rejects "$input"', () {
        final failure = OrderValidator.parseQuantity(input).failureOrNull;
        expect(failure, isA<ValidationFailure>());
        expect(failure!.message, message);
      });
    }
  });

  group('checkAffordable', () {
    Failure? check(OrderSide side, {int qty = 1, String price = '100', String balance = '1000', int held = 0}) =>
        OrderValidator.checkAffordable(
          side: side,
          symbol: 'TCS',
          quantity: qty,
          price: Money.rupees(price),
          balance: Money.rupees(balance),
          heldQuantity: held,
        );

    test('buy within balance passes, including exactly the balance', () {
      expect(check(OrderSide.buy, qty: 10), isNull);
    });

    test('buy above balance names both amounts', () {
      final failure = check(OrderSide.buy, qty: 11);
      expect(failure, isA<InsufficientFundsFailure>());
      expect(failure!.message, 'Insufficient balance: need ₹1,100.00, available ₹1,000.00');
    });

    test('sell without a holding fails', () {
      expect(check(OrderSide.sell)!.message, "You don't hold TCS");
    });

    test('sell above held quantity fails', () {
      expect(check(OrderSide.sell, qty: 3, held: 2)!.message, 'You hold only 2 shares');
      expect(check(OrderSide.sell, qty: 2, held: 2), isNull);
    });
  });
}
