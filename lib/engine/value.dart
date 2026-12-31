import 'dart:math' as math;

import 'rational.dart';

/// Why a sum has no answer.
enum CalcError {
  /// Something is still missing, as in `2 +`.
  incomplete,

  /// The keys do not make a sum, as in `2 × ÷ 3`.
  syntax,

  /// A number was divided by zero.
  divideByZero,

  /// The function has no answer there, as in `√(−4)` or `ln(0)`.
  domain,

  /// The answer is too large to work out.
  tooLarge,

  /// `!` on a number that is not 0, 1, 2, 3 and so on.
  notWholeNumber,
}

/// Thrown by the engine when a sum has no answer.
class CalcException implements Exception {
  const CalcException(this.error);

  final CalcError error;

  @override
  String toString() => 'CalcException(${error.name})';
}

/// Degrees or radians for sin, cos and tan.
enum AngleUnit { degrees, radians }

/// A number in a sum: exact as a fraction where it can be, and the nearest
/// double where it cannot (π, √2, sin 10°).
class CalcValue {
  CalcValue.exact(Rational this.exact) : approx = exact.toDouble();

  const CalcValue.approximate(this.approx) : exact = null;

  factory CalcValue.fromInt(int value) =>
      CalcValue.exact(Rational.fromInt(value));

  /// The fraction, or null when the value is only known to about 16 digits.
  final Rational? exact;

  /// The nearest double. Infinity for an exact value too large for one.
  final double approx;

  bool get isExact => exact != null;

  static const CalcValue pi = CalcValue.approximate(math.pi);
  static const CalcValue e = CalcValue.approximate(math.e);

  /// Fractions past this size (about 1,200 digits) carry on as doubles.
  static const int _maxBits = 4096;

  /// The largest whole number `!` works out: 170! is the last one a
  /// double can hold, and past it other calculators stop too.
  static const int maxFactorial = 170;

  bool get isZero => exact?.isZero ?? approx == 0;

  bool get isNegative => exact?.isNegative ?? approx < 0;

  CalcValue operator +(CalcValue other) {
    final a = exact, b = other.exact;
    if (a != null && b != null) return _exact(a + b);
    return _sum(approx, other.approx);
  }

  CalcValue operator -(CalcValue other) {
    final a = exact, b = other.exact;
    if (a != null && b != null) return _exact(a - b);
    return _sum(approx, -other.approx);
  }

  CalcValue operator *(CalcValue other) {
    final a = exact, b = other.exact;
    if (a != null && b != null) return _exact(a * b);
    return _approx(approx * other.approx);
  }

  CalcValue operator /(CalcValue other) {
    if (other.isZero) throw const CalcException(CalcError.divideByZero);
    final a = exact, b = other.exact;
    if (a != null && b != null) return _exact(a / b);
    return _approx(approx / other.approx);
  }

  CalcValue operator -() {
    final a = exact;
    return a != null ? CalcValue.exact(-a) : CalcValue.approximate(-approx);
  }

  /// This to the power of [exponent].
  CalcValue power(CalcValue exponent) {
    final base = exact, n = exponent.exact;
    if (base != null && n != null && n.isInteger) {
      if (base.isZero && n.isNegative) {
        throw const CalcException(CalcError.divideByZero);
      }
      // Exact while the answer stays a reasonable size.
      if (n.numerator.bitLength <= 20) {
        final times = n.numerator.toInt().abs();
        if (base.bitLength * times <= _maxBits) {
          return CalcValue.exact(base.pow(n.numerator.toInt()));
        }
      }
    }
    if (isZero && exponent.isNegative) {
      throw const CalcException(CalcError.divideByZero);
    }
    if (n != null && n.denominator == BigInt.two) {
      // x^0.5 and x^1.5 go through the square root, which is exact for 4
      // or 2.25.
      return squareRoot().power(
        CalcValue.exact(Rational.fromBigInt(n.numerator)),
      );
    }
    if (approx < 0 && n != null && !n.isInteger) {
      // A root of a negative number is real when it is an odd root, as in
      // (−8)^(1÷3) = −2.
      if (n.denominator.isOdd) {
        final size = math.pow(-approx, exponent.approx).toDouble();
        return _approx(n.numerator.isOdd ? -size : size);
      }
      throw const CalcException(CalcError.domain);
    }
    return _approx(math.pow(approx, exponent.approx).toDouble());
  }

  CalcValue squareRoot() {
    if (isNegative) throw const CalcException(CalcError.domain);
    final a = exact;
    if (a != null) {
      final top = _wholeRoot(a.numerator);
      final bottom = _wholeRoot(a.denominator);
      if (top != null && bottom != null) {
        return CalcValue.exact(Rational(top, bottom));
      }
    }
    return _approx(math.sqrt(approx));
  }

  CalcValue factorial() {
    final int n;
    final a = exact;
    if (a != null) {
      if (!a.isInteger || a.isNegative) {
        throw const CalcException(CalcError.notWholeNumber);
      }
      if (a.numerator > BigInt.from(maxFactorial)) {
        throw const CalcException(CalcError.tooLarge);
      }
      n = a.numerator.toInt();
    } else {
      final rounded = approx.roundToDouble();
      if (approx < 0 || (approx - rounded).abs() > 1e-9) {
        throw const CalcException(CalcError.notWholeNumber);
      }
      if (rounded > maxFactorial) {
        throw const CalcException(CalcError.tooLarge);
      }
      n = rounded.toInt();
    }
    var product = BigInt.one;
    for (var i = 2; i <= n; i++) {
      product *= BigInt.from(i);
    }
    return CalcValue.exact(Rational.fromBigInt(product));
  }

  /// The natural logarithm.
  CalcValue ln() {
    if (isZero || isNegative) throw const CalcException(CalcError.domain);
    if (exact == Rational.one) return CalcValue.fromInt(0);
    return _approx(_log(this));
  }

  /// The logarithm to base ten.
  CalcValue log10() {
    if (isZero || isNegative) throw const CalcException(CalcError.domain);
    final a = exact;
    if (a != null) {
      // Exact for 1000, 0.01 and the other powers of ten.
      final up = a.denominator == BigInt.one ? _powerOfTen(a.numerator) : null;
      if (up != null) return CalcValue.fromInt(up);
      final down = a.numerator == BigInt.one
          ? _powerOfTen(a.denominator)
          : null;
      if (down != null) return CalcValue.fromInt(-down);
    }
    return _approx(_log(this) / math.ln10);
  }

  CalcValue sin(AngleUnit unit) {
    final turn = _twelfths(unit);
    if (turn != null) {
      final known = _sinAtTwelfth[turn % 12];
      if (known != null) return CalcValue.exact(known);
    }
    return _approx(_snap(math.sin(_radians(unit))));
  }

  CalcValue cos(AngleUnit unit) {
    final turn = _twelfths(unit);
    if (turn != null) {
      // cos x = sin(x + 90°)
      final known = _sinAtTwelfth[(turn + 3) % 12];
      if (known != null) return CalcValue.exact(known);
    }
    return _approx(_snap(math.cos(_radians(unit))));
  }

  CalcValue tan(AngleUnit unit) {
    final a = exact;
    if (unit == AngleUnit.degrees && a != null) {
      // Exact at the multiples of 45°, and no answer at 90° and 270°.
      final eighths = a / Rational.fromInt(45);
      if (eighths.isInteger) {
        final step = (eighths.numerator % BigInt.from(4)).toInt();
        if (step == 2) throw const CalcException(CalcError.domain);
        return CalcValue.fromInt(const [0, 1, 0, -1][step]);
      }
    }
    final radians = _radians(unit);
    final cosine = math.cos(radians);
    if (cosine.abs() < 1e-15) throw const CalcException(CalcError.domain);
    return _approx(_snap(math.sin(radians) / cosine));
  }

  /// Where an exact number of degrees falls in steps of 30°, 0 to 11.
  /// Null when it is not on such a step, or the angle is in radians.
  int? _twelfths(AngleUnit unit) {
    final a = exact;
    if (unit != AngleUnit.degrees || a == null) return null;
    final steps = a / Rational.fromInt(30);
    if (!steps.isInteger) return null;
    return (steps.numerator % BigInt.from(12)).toInt();
  }

  /// sin at 0°, 30°, 60° … 330°, where it is a fraction.
  static final List<Rational?> _sinAtTwelfth = [
    Rational.zero,
    Rational(BigInt.one, BigInt.two),
    null,
    Rational.one,
    null,
    Rational(BigInt.one, BigInt.two),
    Rational.zero,
    Rational(-BigInt.one, BigInt.two),
    null,
    -Rational.one,
    null,
    Rational(-BigInt.one, BigInt.two),
  ];

  double _radians(AngleUnit unit) {
    final a = exact;
    if (unit == AngleUnit.degrees && a != null) {
      // Whole turns add nothing. Take them out of the exact angle before it
      // becomes a double, which would lose the digits that set the angle:
      // 10^20 + 1 degrees is 281°, but as a double it is 280°.
      final turns = a.numerator ~/ (a.denominator * BigInt.from(360));
      var rest = a - Rational.fromBigInt(turns * BigInt.from(360));
      if (rest.isNegative) rest += Rational.fromInt(360);
      return rest.toDouble() * math.pi / 180;
    }
    final value = _finite(approx);
    if (unit == AngleUnit.radians) return value;
    // Whole turns add nothing, and taking them out first keeps large
    // angles accurate.
    return (value % 360) * math.pi / 180;
  }

  /// A result this close to zero is a rounding leftover: sin(π) on a
  /// double is 1.2e-16, not 0.
  static double _snap(double value) => value.abs() < 1e-15 ? 0 : value;

  static CalcValue _exact(Rational value) => value.bitLength <= _maxBits
      ? CalcValue.exact(value)
      : _approx(value.toDouble());

  static CalcValue _approx(double value) =>
      CalcValue.approximate(_finite(value));

  static double _finite(double value) {
    if (value.isNaN) throw const CalcException(CalcError.domain);
    if (value.isInfinite) throw const CalcException(CalcError.tooLarge);
    return value;
  }

  /// [a] + [b] on doubles. Two values that cancel out leave a rounding
  /// leftover (√2 × √2 − 2 gives 4e-16); that leftover is zero.
  static CalcValue _sum(double a, double b) {
    final sum = _finite(a + b);
    final size = math.max(a.abs(), b.abs());
    if (sum != 0 && sum.abs() <= 8 * 2.220446049250313e-16 * size) {
      return const CalcValue.approximate(0);
    }
    return CalcValue.approximate(sum);
  }

  /// The natural logarithm, also of an exact value too large or too small
  /// for a double.
  static double _log(CalcValue value) {
    final a = value.exact;
    if (a != null && (value.approx.isInfinite || value.approx == 0)) {
      return _logBig(a.numerator) - _logBig(a.denominator);
    }
    return math.log(_finite(value.approx));
  }

  static double _logBig(BigInt value) {
    final shift = math.max(0, value.bitLength - 900);
    return math.log((value >> shift).toDouble()) + shift * math.ln2;
  }

  /// The whole square root of [value], or null when it has none.
  static BigInt? _wholeRoot(BigInt value) {
    if (value.isNegative) return null;
    if (value < BigInt.two) return value;
    // Newton's method from above.
    var x = BigInt.one << ((value.bitLength + 1) ~/ 2);
    while (true) {
      final next = (x + value ~/ x) >> 1;
      if (next >= x) break;
      x = next;
    }
    return x * x == value ? x : null;
  }

  /// n when [value] is 10 to the n (n ≥ 0), otherwise null.
  static int? _powerOfTen(BigInt value) {
    final text = value.toString();
    if (text[0] != '1') return null;
    for (var i = 1; i < text.length; i++) {
      if (text.codeUnitAt(i) != 0x30) return null;
    }
    return text.length - 1;
  }

  /// Text that [CalcValue.tryDecode] reads back, for the history kept on
  /// the device.
  String encode() => exact?.toString() ?? '~$approx';

  static CalcValue? tryDecode(String text) {
    if (text.startsWith('~')) {
      final value = double.tryParse(text.substring(1));
      if (value == null || !value.isFinite) return null;
      return CalcValue.approximate(value);
    }
    final fraction = Rational.tryParseFraction(text);
    if (fraction == null || fraction.bitLength > _maxBits) return null;
    return CalcValue.exact(fraction);
  }

  @override
  bool operator ==(Object other) =>
      other is CalcValue &&
      (exact != null ? other.exact == exact : other.exact == null) &&
      (exact != null || other.approx == approx);

  @override
  int get hashCode => exact?.hashCode ?? approx.hashCode;

  @override
  String toString() => encode();
}
