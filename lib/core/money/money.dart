/// An exact amount of Indian rupees, stored as an integer number of paise.
///
/// Floating point is never used for money: `0.1 + 0.2 != 0.3` in a double,
/// but integer paise add, subtract and multiply exactly.
final class Money implements Comparable<Money> {
  const Money.paise(this.paise);

  static const Money zero = Money.paise(0);

  /// Smallest price step on the exchange: ₹0.05.
  static const int tickSizePaise = 5;

  /// Parses a rupee string such as `"1234.5"` or `"-12.05"` without going
  /// through a double. Returns `null` if the text is not a valid amount or
  /// has more than two decimal places.
  static Money? tryParseRupees(String input) {
    final text = input.trim();
    final match = RegExp(r'^(-)?(\d+)(?:\.(\d{1,2}))?$').firstMatch(text);
    if (match == null) return null;
    final negative = match.group(1) != null;
    final rupees = int.parse(match.group(2)!);
    final fraction = (match.group(3) ?? '').padRight(2, '0');
    final paise = rupees * 100 + int.parse(fraction);
    return Money.paise(negative ? -paise : paise);
  }

  /// Parses a rupee string, throwing [FormatException] if it is invalid.
  /// Intended for trusted constants such as catalog prices.
  factory Money.rupees(String input) {
    final value = tryParseRupees(input);
    if (value == null) throw FormatException('Invalid rupee amount', input);
    return value;
  }

  final int paise;

  bool get isNegative => paise < 0;
  bool get isZero => paise == 0;
  bool get isPositive => paise > 0;

  Money operator +(Money other) => Money.paise(paise + other.paise);
  Money operator -(Money other) => Money.paise(paise - other.paise);
  Money operator -() => Money.paise(-paise);

  /// Multiplies by a whole quantity, e.g. order value = LTP × qty.
  Money times(int quantity) => Money.paise(paise * quantity);

  /// Divides by a whole quantity, rounding half away from zero to the paisa.
  /// Used for display-only values such as average cost.
  Money dividedBy(int divisor) {
    if (divisor == 0) throw ArgumentError.value(divisor, 'divisor', 'must not be zero');
    return Money.paise(divideRoundHalfUp(paise, divisor));
  }

  /// `this × numerator ÷ denominator`, rounded half away from zero.
  /// Used to release a proportional share of invested cost on a partial sell.
  Money proportion(int numerator, int denominator) {
    if (denominator == 0) throw ArgumentError.value(denominator, 'denominator', 'must not be zero');
    return Money.paise(divideRoundHalfUp(paise * numerator, denominator));
  }

  bool operator <(Money other) => paise < other.paise;
  bool operator <=(Money other) => paise <= other.paise;
  bool operator >(Money other) => paise > other.paise;
  bool operator >=(Money other) => paise >= other.paise;

  @override
  int compareTo(Money other) => paise.compareTo(other.paise);

  @override
  bool operator ==(Object other) => other is Money && other.paise == paise;

  @override
  int get hashCode => paise.hashCode;

  @override
  String toString() => 'Money(${paise}p)';
}

/// Integer division rounding half away from zero (2.5 → 3, −2.5 → −3).
int divideRoundHalfUp(int numerator, int denominator) {
  if (denominator < 0) return divideRoundHalfUp(-numerator, -denominator);
  final quotient = numerator ~/ denominator;
  final remainder = numerator.remainder(denominator);
  if (remainder.abs() * 2 >= denominator) {
    return numerator.isNegative ? quotient - 1 : quotient + 1;
  }
  return quotient;
}

/// `part / whole` expressed in basis points (1 bp = 0.01%), rounded half up.
/// Returns 0 when [whole] is zero, so an empty portfolio shows 0.00%.
int basisPoints(Money part, Money whole) {
  if (whole.isZero) return 0;
  return divideRoundHalfUp(part.paise * 10000, whole.paise.abs());
}
