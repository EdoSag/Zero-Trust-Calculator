import 'dart:math' as math;

/// An exact fraction of two whole numbers, always in lowest terms with a
/// positive denominator. Sums stay exact with it: 0.1 + 0.2 is 0.3, and
/// 1 ÷ 3 × 3 is 1.
class Rational implements Comparable<Rational> {
  factory Rational(BigInt numerator, BigInt denominator) {
    if (denominator == BigInt.zero) {
      throw ArgumentError('A fraction cannot be over zero');
    }
    if (denominator.isNegative) {
      numerator = -numerator;
      denominator = -denominator;
    }
    final gcd = numerator.gcd(denominator);
    if (gcd > BigInt.one) {
      numerator = numerator ~/ gcd;
      denominator = denominator ~/ gcd;
    }
    return Rational._(numerator, denominator);
  }

  const Rational._(this.numerator, this.denominator);

  factory Rational.fromInt(int value) =>
      Rational._(BigInt.from(value), BigInt.one);

  factory Rational.fromBigInt(BigInt value) => Rational._(value, BigInt.one);

  /// Reads plain decimal text such as `12`, `0.5`, `5.` or `1.5e-7`, with
  /// an optional sign. Null when [text] is not a number.
  static Rational? tryParse(String text) {
    final match = _decimal.firstMatch(text.trim());
    if (match == null) return null;
    final whole = match.group(2) ?? '';
    final fraction = match.group(3) ?? '';
    if (whole.isEmpty && fraction.isEmpty) return null;
    var numerator = BigInt.parse('${whole.isEmpty ? '0' : whole}$fraction');
    if (match.group(1) == '-') numerator = -numerator;
    var power = -fraction.length;
    final exponent = match.group(4);
    if (exponent != null) power += int.parse(exponent);
    if (power.abs() > 100000) return null;
    return power >= 0
        ? Rational(numerator * _ten.pow(power), BigInt.one)
        : Rational(numerator, _ten.pow(-power));
  }

  static final RegExp _decimal = RegExp(
    r'^([+-])?(\d*)(?:\.(\d*))?(?:[eE]([+-]?\d+))?$',
  );

  static final BigInt _ten = BigInt.from(10);

  static final Rational zero = Rational.fromInt(0);
  static final Rational one = Rational.fromInt(1);

  final BigInt numerator;
  final BigInt denominator;

  bool get isZero => numerator == BigInt.zero;
  bool get isNegative => numerator.isNegative;
  bool get isInteger => denominator == BigInt.one;

  /// How large the two halves are, in bits. The engine stops being exact
  /// past a limit, so that a sum cannot grow without end.
  int get bitLength => math.max(numerator.bitLength, denominator.bitLength);

  Rational operator +(Rational other) => Rational(
    numerator * other.denominator + other.numerator * denominator,
    denominator * other.denominator,
  );

  Rational operator -(Rational other) => Rational(
    numerator * other.denominator - other.numerator * denominator,
    denominator * other.denominator,
  );

  Rational operator *(Rational other) =>
      Rational(numerator * other.numerator, denominator * other.denominator);

  /// Throws [ArgumentError] when [other] is zero.
  Rational operator /(Rational other) =>
      Rational(numerator * other.denominator, denominator * other.numerator);

  Rational operator -() => Rational._(-numerator, denominator);

  Rational abs() => isNegative ? -this : this;

  /// This to a whole power. Throws [ArgumentError] for zero to a negative
  /// power.
  Rational pow(int exponent) {
    if (exponent >= 0) {
      return Rational._(numerator.pow(exponent), denominator.pow(exponent));
    }
    return Rational(denominator.pow(-exponent), numerator.pow(-exponent));
  }

  /// The nearest double. Infinity when it is too large for one.
  double toDouble() {
    if (isZero) return 0;
    if (numerator.bitLength < 1000 && denominator.bitLength < 1000) {
      return numerator.toDouble() / denominator.toDouble();
    }
    // Keep 64 bits of the quotient and put the scale back afterwards, in
    // two steps so that the scale itself cannot overflow first.
    final shift = 64 - (numerator.bitLength - denominator.bitLength);
    final quotient = shift >= 0
        ? (numerator << shift) ~/ denominator
        : numerator ~/ (denominator << -shift);
    final half = -shift ~/ 2;
    return quotient.toDouble() *
        math.pow(2.0, half) *
        math.pow(2.0, -shift - half);
  }

  @override
  int compareTo(Rational other) =>
      (numerator * other.denominator).compareTo(other.numerator * denominator);

  @override
  bool operator ==(Object other) =>
      other is Rational &&
      other.numerator == numerator &&
      other.denominator == denominator;

  @override
  int get hashCode => Object.hash(numerator, denominator);

  /// `3/4`, or `3` for a whole number. Read back by [Rational.tryParseFraction].
  @override
  String toString() => isInteger ? '$numerator' : '$numerator/$denominator';

  /// Reads what [toString] writes. Null when [text] is something else.
  static Rational? tryParseFraction(String text) {
    final parts = text.split('/');
    if (parts.isEmpty || parts.length > 2) return null;
    final numerator = BigInt.tryParse(parts[0]);
    final denominator = parts.length == 2
        ? BigInt.tryParse(parts[1])
        : BigInt.one;
    if (numerator == null || denominator == null) return null;
    if (denominator == BigInt.zero) return null;
    return Rational(numerator, denominator);
  }
}
