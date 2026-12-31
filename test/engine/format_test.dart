import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_calculator/engine/format.dart';
import 'package:zerotrust_calculator/engine/rational.dart';
import 'package:zerotrust_calculator/engine/tokens.dart';
import 'package:zerotrust_calculator/engine/value.dart';

import '../support/sum.dart';

String f(String decimal) => formatRational(Rational.tryParse(decimal)!);

void main() {
  test('whole numbers, with thousands grouped', () {
    expect(f('0'), '0');
    expect(f('7'), '7');
    expect(f('1000'), '1,000');
    expect(f('1234567'), '1,234,567');
    expect(f('-1234'), '−1,234');
    expect(f('999999999999999'), '999,999,999,999,999');
  });

  test('decimals, without trailing zeros', () {
    expect(f('0.5'), '0.5');
    expect(f('2.50'), '2.5');
    expect(f('1234.5678'), '1,234.5678');
    expect(f('-0.125'), '−0.125');
    expect(f('0.000000001'), '0.000000001');
  });

  test('twelve digits, the last one rounded', () {
    expect(
      formatRational(Rational(BigInt.one, BigInt.from(3))),
      '0.333333333333',
    );
    expect(
      formatRational(Rational(BigInt.two, BigInt.from(3))),
      '0.666666666667',
    );
    expect(f('123456.7890123456'), '123,456.789012');
    expect(f('0.0001234567890123456'), '0.000123456789012');
    expect(f('2.00000000000049'), '2');
    expect(f('2.000000000005'), '2.00000000001');
    expect(f('2.0000000000005'), '2');
  });

  test('rounding carries into the next place', () {
    expect(f('9.9999999999999'), '10');
    expect(f('0.99999999999999'), '1');
    expect(f('999.9999999999999'), '1,000');
    expect(f('999999999999999.9'), '1E15');
    expect(f('0.00000000099999999999999'), '0.000000001');
  });

  test('a long whole part keeps all its digits and drops the decimals', () {
    expect(f('123456789012345.4'), '123,456,789,012,345');
    expect(f('12345678901234.56'), '12,345,678,901,235');
    expect(f('1234567890123.456'), '1,234,567,890,123');
  });

  test('the short form for very large and very small numbers', () {
    expect(f('1000000000000000'), '1E15');
    expect(f('1500000000000000000000'), '1.5E21');
    expect(f('-1234567890123456789'), '−1.23456789012E18');
    expect(f('0.0000000001'), '1E−10');
    expect(f('0.00000000015'), '1.5E−10');
    expect(f('-0.000000000000123456'), '−1.23456E−13');
  });

  test('a value known only as a double', () {
    expect(formatValue(const CalcValue.approximate(0.1 + 0.2)), '0.3');
    expect(formatValue(const CalcValue.approximate(1e21)), '1E21');
    expect(formatValue(const CalcValue.approximate(-2.5)), '−2.5');
    expect(formatValue(const CalcValue.approximate(0)), '0');
    expect(formatValue(const CalcValue.approximate(1.5e-300)), '1.5E−300');
    expect(
      formatValue(const CalcValue.approximate(5e-324)),
      '4.94065645841E−324',
    );
  });

  test('a number while it is typed', () {
    expect(formatTyped('0'), '0');
    expect(formatTyped('1234'), '1,234');
    expect(formatTyped('1234.'), '1,234.');
    expect(formatTyped('1234.50'), '1,234.50');
    expect(formatTyped('0.000'), '0.000');
  });

  test('a calculation as shown', () {
    expect(formatTokens(sum('2+3×4')), '2 + 3 × 4');
    expect(formatTokens(sum('1234.5÷(2−7)')), '1,234.5 ÷ (2 − 7)');
    expect(formatTokens(sum('−5+3')), '−5 + 3');
    expect(formatTokens(sum('2×−3')), '2 × −3');
    expect(formatTokens(sum('(−4)²')), '(−4)²');
    expect(formatTokens(sum('2^10')), '2^10');
    expect(formatTokens(sum('2^−3')), '2^−3');
    expect(formatTokens(sum('sin(30)+√(16)')), 'sin(30) + √(16)');
    expect(formatTokens(sum('2π')), '2π');
    expect(formatTokens(sum('5!+20%')), '5! + 20%');
    expect(formatTokens(const []), '');
    expect(
      formatTokens([
        ValueToken(CalcValue.exact(Rational(BigInt.one, BigInt.from(3)))),
        const OperatorToken(Operator.add),
        const NumberToken('1'),
      ]),
      '0.333333333333 + 1',
    );
  });

  test('a carried answer below zero goes in brackets before ^, ² and !', () {
    final minusTwo = ValueToken(CalcValue.fromInt(-2));
    List<Token> after(String rest) => [minusTwo, ...sum(rest)];
    expect(formatTokens(after('²')), '(−2)²');
    expect(formatTokens(after('^3')), '(−2)^3');
    expect(formatTokens(after('!')), '(−2)!');
    expect(formatTokens(after('+2')), '−2 + 2');
    expect(formatTokens(after('%')), '−2%');
    expect(formatTokens([...sum('2^'), minusTwo]), '2^−2');
    expect(formatTokens([minusTwo]), '−2');
    expect(formatTokens([ValueToken(CalcValue.fromInt(2)), ...sum('²')]), '2²');
  });

  test('an answer for other apps', () {
    expect(plainNumber('1,234,567.5'), '1234567.5');
    expect(plainNumber('−2.5'), '-2.5');
    expect(plainNumber('1.5E−10'), '1.5E-10');
  });
}
