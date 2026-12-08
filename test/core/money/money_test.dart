import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/core/money/money.dart';
import 'package:trade_app/core/money/money_format.dart';

void main() {
  group('Money arithmetic', () {
    test('multiplication by quantity is exact', () {
      expect(Money.rupees('1234.55').times(3), Money.rupees('3703.65'));
    });

    test('adding many small amounts does not drift', () {
      var total = Money.zero;
      for (var i = 0; i < 1000; i++) {
        total += Money.rupees('0.10');
      }
      expect(total, Money.rupees('100.00'));
    });

    test('parses rupee strings without doubles', () {
      expect(Money.tryParseRupees('12.5')!.paise, 1250);
      expect(Money.tryParseRupees('-0.05')!.paise, -5);
      expect(Money.tryParseRupees('1.234'), isNull);
      expect(Money.tryParseRupees('abc'), isNull);
      expect(Money.tryParseRupees(''), isNull);
    });

    test('dividedBy rounds half up to the paisa', () {
      // ₹100.00 / 3 = 33.333… → ₹33.33
      expect(Money.rupees('100').dividedBy(3), Money.rupees('33.33'));
      // ₹0.05 / 2 = 2.5 paise → 3 paise
      expect(const Money.paise(5).dividedBy(2), const Money.paise(3));
      expect(const Money.paise(-5).dividedBy(2), const Money.paise(-3));
    });

    test('proportion releases a share of cost', () {
      // invested ₹1000 for 3 shares, selling 1 → ₹333.33
      expect(Money.rupees('1000').proportion(1, 3), Money.rupees('333.33'));
    });
  });

  group('basisPoints', () {
    test('computes percentage in hundredths', () {
      expect(basisPoints(Money.rupees('12.40'), Money.rupees('2950')), 42);
      expect(basisPoints(Money.rupees('-50'), Money.rupees('1000')), -500);
    });

    test('returns 0 for a zero base', () {
      expect(basisPoints(Money.rupees('10'), Money.zero), 0);
    });
  });

  group('MoneyFormat', () {
    test('uses Indian digit grouping', () {
      expect(MoneyFormat.rupees(Money.rupees('1234567.85')), '₹12,34,567.85');
      expect(MoneyFormat.rupees(Money.rupees('0.05')), '₹0.05');
    });

    test('signs change values', () {
      expect(MoneyFormat.signedRupees(Money.rupees('12.4')), '+₹12.40');
      expect(MoneyFormat.signedRupees(Money.rupees('-3.05')), '−₹3.05');
      expect(MoneyFormat.signedRupees(Money.zero), '₹0.00');
    });

    test('formats basis points as percent', () {
      expect(MoneyFormat.signedPercent(42), '+0.42%');
      expect(MoneyFormat.signedPercent(-125), '−1.25%');
      expect(MoneyFormat.signedPercent(0), '0.00%');
    });
  });
}
