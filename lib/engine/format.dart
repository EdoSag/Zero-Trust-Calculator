import 'rational.dart';
import 'tokens.dart';
import 'value.dart';

/// How many digits an answer shows. A double is good for 15 to 16, so 12
/// keeps rounding leftovers (0.30000000000000004) off the screen.
const int significantDigits = 12;

/// Whole numbers show every digit up to this many, then switch to the
/// short form (1.5E20).
const int maxPlainDigits = 15;

/// The smallest number written out in full is 0.000000001; below it the
/// short form is used (1.5E-10).
const int _minPlainExponent = -9;

final BigInt _ten = BigInt.from(10);

/// [value] as shown on screen: `1,234.5`, `0.333333333333`, `1.5E20`.
///
/// Always with `,` between thousands and `.` before the decimals, in
/// English and in Hebrew alike.
String formatValue(CalcValue value) {
  final exact =
      value.exact ?? Rational.tryParse(value.approx.toStringAsExponential(14));
  if (exact == null) return value.approx.toString();
  return formatRational(exact);
}

String formatRational(Rational value) {
  if (value.isZero) return '0';
  final sign = value.isNegative ? '−' : '';
  final size = value.abs();
  var exponent = _exponent(size);
  final plain = exponent < maxPlainDigits && exponent >= _minPlainExponent;
  // A plain number never drops digits before the point.
  final digits = plain && exponent + 1 > significantDigits
      ? exponent + 1
      : significantDigits;
  var mantissa = _rounded(size, digits - 1 - exponent);
  if (mantissa == _ten.pow(digits)) {
    // 9.9999999999999 rounds up to 10.
    mantissa = mantissa ~/ _ten;
    exponent++;
  }
  final text = mantissa.toString();
  if (exponent >= maxPlainDigits || exponent < _minPlainExponent) {
    final rest = _trimZeros(text.substring(1));
    return '$sign${text[0]}${rest.isEmpty ? '' : '.$rest'}E'
        '${exponent < 0 ? '−' : ''}${exponent.abs()}';
  }
  if (exponent < 0) {
    final rest = _trimZeros('${'0' * (-exponent - 1)}$text');
    return '${sign}0.$rest';
  }
  final whole = text.substring(0, exponent + 1);
  final rest = _trimZeros(text.substring(exponent + 1));
  return '$sign${groupThousands(whole)}${rest.isEmpty ? '' : '.$rest'}';
}

/// [value] × 10^[scale], rounded to the nearest whole number, halves away
/// from zero. [value] is positive.
BigInt _rounded(Rational value, int scale) {
  var top = value.numerator;
  var bottom = value.denominator;
  if (scale >= 0) {
    top *= _ten.pow(scale);
  } else {
    bottom *= _ten.pow(-scale);
  }
  return (top * BigInt.two + bottom) ~/ (bottom * BigInt.two);
}

/// The power of ten of the first digit of [value] (positive): 0 for 5,
/// 2 for 123.4, −3 for 0.0012.
int _exponent(Rational value) {
  // A first guess from the lengths, right to within one.
  var exponent =
      value.numerator.toString().length - value.denominator.toString().length;
  bool atLeast(int power) => power >= 0
      ? value.numerator >= value.denominator * _ten.pow(power)
      : value.numerator * _ten.pow(-power) >= value.denominator;
  while (!atLeast(exponent)) {
    exponent--;
  }
  while (atLeast(exponent + 1)) {
    exponent++;
  }
  return exponent;
}

String _trimZeros(String digits) {
  var end = digits.length;
  while (end > 0 && digits.codeUnitAt(end - 1) == 0x30) {
    end--;
  }
  return digits.substring(0, end);
}

/// `1234567` as `1,234,567`.
String groupThousands(String digits) {
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return out.toString();
}

/// A number while it is typed: thousands grouped, and the decimals left
/// as typed (`1,234.50`, `0.`).
String formatTyped(String text) {
  final point = text.indexOf('.');
  if (point < 0) return groupThousands(text);
  return '${groupThousands(text.substring(0, point))}${text.substring(point)}';
}

/// The sum as shown on screen and kept in the history: `2 × (3 + 4)`.
String formatTokens(List<Token> tokens) {
  final out = StringBuffer();
  Token? before;
  for (var i = 0; i < tokens.length; i++) {
    final token = tokens[i];
    switch (token) {
      case NumberToken(:final text):
        out.write(formatTyped(text));
      case ValueToken(:final value):
        // A carried answer is one number, so −2 squared is 4. Written bare
        // as −2² it would read as −(2²), so it goes in brackets before a
        // power, a square or a factorial.
        final shown = formatValue(value);
        final bracket =
            shown.startsWith('−') &&
            i + 1 < tokens.length &&
            _bindsTighterThanSign(tokens[i + 1]);
        out.write(bracket ? '($shown)' : shown);
      case OperatorToken(:final op):
        // A minus that is a sign sits against its number: 2 × −3, (−5).
        final sign =
            op == Operator.subtract &&
            (before == null || before is OperatorToken || before is OpenParen);
        if (sign || op == Operator.power) {
          out.write(op.symbol);
        } else {
          out.write(' ${op.symbol} ');
        }
      case FunctionToken(:final function):
        out.write(function.symbol);
      case ConstantToken(:final constant):
        out.write(constant.symbol);
      case PostfixToken(:final postfix):
        out.write(postfix.symbol);
      case OpenParen():
        out.write('(');
      case CloseParen():
        out.write(')');
    }
    before = token;
  }
  return out.toString();
}

/// Whether [next] takes hold of a number before a minus sign in front of
/// it does: the `^`, `²` and `!` after −2 in `−2²`.
bool _bindsTighterThanSign(Token next) => switch (next) {
  OperatorToken(:final op) => op == Operator.power,
  PostfixToken(:final postfix) =>
    postfix == Postfix.square || postfix == Postfix.factorial,
  _ => false,
};

/// An answer as shown, turned into what other apps read as a number:
/// `1,234.5` becomes `1234.5` and `−2` becomes `-2`.
String plainNumber(String shown) =>
    shown.replaceAll(',', '').replaceAll('−', '-');
