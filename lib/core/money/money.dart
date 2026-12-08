final class Money implements Comparable<Money> {
  const Money.paise(this.paise);

  static const Money zero = Money.paise(0);

  static const int tickSizePaise = 5;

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

  Money times(int quantity) => Money.paise(paise * quantity);

  Money dividedBy(int divisor) {
    if (divisor == 0) throw ArgumentError.value(divisor, 'divisor', 'must not be zero');
    return Money.paise(divideRoundHalfUp(paise, divisor));
  }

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

int divideRoundHalfUp(int numerator, int denominator) {
  if (denominator < 0) return divideRoundHalfUp(-numerator, -denominator);
  final quotient = numerator ~/ denominator;
  final remainder = numerator.remainder(denominator);
  if (remainder.abs() * 2 >= denominator) {
    return numerator.isNegative ? quotient - 1 : quotient + 1;
  }
  return quotient;
}

int basisPoints(Money part, Money whole) {
  if (whole.isZero) return 0;
  return divideRoundHalfUp(part.paise * 10000, whole.paise.abs());
}
