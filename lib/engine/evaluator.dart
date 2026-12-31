import 'rational.dart';
import 'tokens.dart';
import 'value.dart';

/// Works out [tokens]. Brackets still open at the end are closed, so
/// `2 × (3 + 4` is 14. Throws [CalcException] when there is no answer.
///
/// The order of working, from first to last: brackets and functions; `!`,
/// `%` and `²`; `^` (from the right, so 2^3^2 is 2^9); a leading minus
/// (so −3² is −9); `×` and `÷`; `+` and `−`. Two values side by side are
/// multiplied: `2π`, `3(4 + 1)`.
///
/// Percent follows pocket calculators: `200 + 10%` is 220 and `200 − 10%`
/// is 180 (ten percent of the 200), and anywhere else `10%` is 0.1.
CalcValue evaluate(List<Token> tokens, {AngleUnit angle = AngleUnit.degrees}) {
  if (tokens.isEmpty) throw const CalcException(CalcError.incomplete);
  final parser = _Parser(tokens, angle);
  final result = parser.expression();
  if (!parser.atEnd) throw const CalcException(CalcError.syntax);
  return result.value;
}

/// [evaluate], or null when there is no answer.
CalcValue? tryEvaluate(
  List<Token> tokens, {
  AngleUnit angle = AngleUnit.degrees,
}) {
  try {
    return evaluate(tokens, angle: angle);
  } on CalcException {
    return null;
  }
}

/// A value on the way up through the parser. [percentOf] is set while it
/// is still a bare `n%`, which `+` and `−` read as "n percent of the
/// left side".
class _Part {
  const _Part(this.value, {this.percentOf});

  final CalcValue value;
  final CalcValue? percentOf;
}

class _Parser {
  _Parser(this._tokens, this._angle);

  final List<Token> _tokens;
  final AngleUnit _angle;
  int _at = 0;
  int _depth = 0;

  static final CalcValue _hundred = CalcValue.fromInt(100);

  bool get atEnd => _at >= _tokens.length;

  Token? get _next => atEnd ? null : _tokens[_at];

  bool _takeOperator(Operator op) {
    final next = _next;
    if (next is OperatorToken && next.op == op) {
      _at++;
      return true;
    }
    return false;
  }

  _Part expression() {
    var left = _term();
    while (true) {
      final bool add;
      if (_takeOperator(Operator.add)) {
        add = true;
      } else if (_takeOperator(Operator.subtract)) {
        add = false;
      } else {
        return left;
      }
      final right = _term();
      final percent = right.percentOf;
      final amount = percent != null
          ? left.value * percent / _hundred
          : right.value;
      left = _Part(add ? left.value + amount : left.value - amount);
    }
  }

  _Part _term() {
    var left = _signed();
    while (true) {
      if (_takeOperator(Operator.multiply)) {
        left = _Part(left.value * _signed().value);
      } else if (_takeOperator(Operator.divide)) {
        left = _Part(left.value / _signed().value);
      } else if (_startsValue(_next)) {
        // 2π, 3(4 + 1), (1 + 2)(3 + 4)
        left = _Part(left.value * _power().value);
      } else {
        return left;
      }
    }
  }

  static bool _startsValue(Token? token) =>
      token is NumberToken ||
      token is ValueToken ||
      token is ConstantToken ||
      token is FunctionToken ||
      token is OpenParen;

  _Part _signed() {
    if (_takeOperator(Operator.subtract)) return _Part(-_signed().value);
    if (_takeOperator(Operator.add)) return _Part(_signed().value);
    return _power();
  }

  _Part _power() {
    final base = _postfix();
    if (_takeOperator(Operator.power)) {
      // From the right, and the exponent may carry its own minus: 2^−3.
      return _Part(base.value.power(_signed().value));
    }
    return base;
  }

  _Part _postfix() {
    var part = _Part(_primary());
    while (true) {
      final next = _next;
      if (next is! PostfixToken) return part;
      _at++;
      part = switch (next.postfix) {
        Postfix.factorial => _Part(part.value.factorial()),
        Postfix.square => _Part(part.value * part.value),
        Postfix.percent => _Part(part.value / _hundred, percentOf: part.value),
      };
    }
  }

  CalcValue _primary() {
    final token = _next;
    if (token == null) throw const CalcException(CalcError.incomplete);
    _at++;
    switch (token) {
      case NumberToken(:final text):
        final number = Rational.tryParse(text);
        if (number == null) throw const CalcException(CalcError.syntax);
        return CalcValue.exact(number);
      case ValueToken(:final value):
        return value;
      case ConstantToken(:final constant):
        return switch (constant) {
          Constant.pi => CalcValue.pi,
          Constant.e => CalcValue.e,
        };
      case OpenParen():
        return _bracket();
      case FunctionToken(:final function):
        if (_next is! OpenParen) {
          throw CalcException(atEnd ? CalcError.incomplete : CalcError.syntax);
        }
        _at++;
        final inside = _bracket();
        return switch (function) {
          CalcFunction.sin => inside.sin(_angle),
          CalcFunction.cos => inside.cos(_angle),
          CalcFunction.tan => inside.tan(_angle),
          CalcFunction.ln => inside.ln(),
          CalcFunction.log => inside.log10(),
          CalcFunction.sqrt => inside.squareRoot(),
        };
      case OperatorToken() || PostfixToken() || CloseParen():
        throw const CalcException(CalcError.syntax);
    }
  }

  /// The inside of a bracket, after its `(`. The `)` may be missing at
  /// the very end.
  CalcValue _bracket() {
    // Far more than anyone types, and it keeps a pasted or restored sum
    // from running the stack out.
    if (++_depth > 200) throw const CalcException(CalcError.syntax);
    final inside = expression().value;
    _depth--;
    if (_next is CloseParen) {
      _at++;
    } else if (!atEnd) {
      throw const CalcException(CalcError.syntax);
    }
    return inside;
  }
}
