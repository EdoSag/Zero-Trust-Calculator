import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_calculator/engine/rational.dart';

Rational r(int n, [int d = 1]) => Rational(BigInt.from(n), BigInt.from(d));

void main() {
  test('a fraction is kept in lowest terms with the sign on top', () {
    expect(r(6, 8), r(3, 4));
    expect(r(3, -4).numerator, BigInt.from(-3));
    expect(r(3, -4).denominator, BigInt.from(4));
    expect(r(0, 5), Rational.zero);
    expect(() => r(1, 0), throwsArgumentError);
  });

  test('sums are exact', () {
    expect(r(1, 10) + r(2, 10), r(3, 10));
    expect(r(1, 3) * r(3), Rational.one);
    expect(r(1, 2) - r(1, 3), r(1, 6));
    expect(r(1, 2) / r(1, 4), r(2));
    expect(-r(1, 2), r(-1, 2));
    expect(r(-5, 3).abs(), r(5, 3));
    expect(() => r(1) / Rational.zero, throwsArgumentError);
  });

  test('whole powers, also negative ones', () {
    expect(r(2).pow(10), r(1024));
    expect(r(2).pow(-2), r(1, 4));
    expect(r(-2, 3).pow(3), r(-8, 27));
    expect(r(5).pow(0), Rational.one);
    expect(() => Rational.zero.pow(-1), throwsArgumentError);
  });

  test('reads decimal text', () {
    expect(Rational.tryParse('12'), r(12));
    expect(Rational.tryParse('0.5'), r(1, 2));
    expect(Rational.tryParse('5.'), r(5));
    expect(Rational.tryParse('.25'), r(1, 4));
    expect(Rational.tryParse('-1.5'), r(-3, 2));
    expect(Rational.tryParse('1.5e3'), r(1500));
    expect(Rational.tryParse('1.5e-3'), r(3, 2000));
    expect(Rational.tryParse(''), isNull);
    expect(Rational.tryParse('.'), isNull);
    expect(Rational.tryParse('1.2.3'), isNull);
    expect(Rational.tryParse('abc'), isNull);
    // Not a number anyone means, and it would take all the memory.
    expect(Rational.tryParse('1e999999999'), isNull);
  });

  test('writes and reads itself back', () {
    for (final value in [r(3, 4), r(-7), Rational.zero, r(-22, 7)]) {
      expect(Rational.tryParseFraction('$value'), value);
    }
    expect('${r(3, 4)}', '3/4');
    expect('${r(8, 4)}', '2');
    expect(Rational.tryParseFraction('1/0'), isNull);
    expect(Rational.tryParseFraction('1/2/3'), isNull);
    expect(Rational.tryParseFraction('x'), isNull);
  });

  test('compares', () {
    expect(r(1, 3).compareTo(r(1, 2)), lessThan(0));
    expect(r(-1, 3).compareTo(r(-1, 2)), greaterThan(0));
    expect(r(2, 4).compareTo(r(1, 2)), 0);
  });

  test('the nearest double, also for very large and very small values', () {
    expect(r(1, 4).toDouble(), 0.25);
    expect(r(-1, 3).toDouble(), closeTo(-1 / 3, 1e-16));
    final big = Rational.fromBigInt(BigInt.from(10).pow(400));
    expect(big.toDouble(), double.infinity);
    expect((big / (big * r(4))).toDouble(), 0.25);
    final huge = Rational(BigInt.from(10).pow(400), BigInt.from(10).pow(398));
    expect(huge.toDouble(), 100);
    final tiny = Rational(BigInt.one, BigInt.from(10).pow(400));
    expect(tiny.toDouble(), 0);
    final small = Rational(BigInt.from(3), BigInt.from(10).pow(320));
    expect(small.toDouble(), closeTo(3e-320, 1e-322));
  });
}
