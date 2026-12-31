import 'value.dart';

/// One key's worth of a sum. A sum is a list of these, in the order they
/// were typed.
sealed class Token {
  const Token();
}

/// A number as typed, digit by digit: `12`, `0.`, `3.50`.
class NumberToken extends Token {
  const NumberToken(this.text);

  final String text;

  bool get hasPoint => text.contains('.');

  /// How many digits it has, not counting the point.
  int get digits => hasPoint ? text.length - 1 : text.length;

  @override
  bool operator ==(Object other) => other is NumberToken && other.text == text;

  @override
  int get hashCode => text.hashCode;

  @override
  String toString() => 'Number($text)';
}

/// An answer carried into the next sum, kept whole and not as the rounded
/// text on screen.
class ValueToken extends Token {
  const ValueToken(this.value);

  final CalcValue value;

  @override
  bool operator ==(Object other) => other is ValueToken && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'Value($value)';
}

enum Operator {
  add('+'),
  subtract('−'),
  multiply('×'),
  divide('÷'),
  power('^');

  const Operator(this.symbol);

  final String symbol;
}

class OperatorToken extends Token {
  const OperatorToken(this.op);

  final Operator op;

  @override
  bool operator ==(Object other) => other is OperatorToken && other.op == op;

  @override
  int get hashCode => op.hashCode;

  @override
  String toString() => 'Operator(${op.symbol})';
}

/// A function. In a sum it is always followed by an [OpenParen].
enum CalcFunction {
  sin('sin'),
  cos('cos'),
  tan('tan'),
  ln('ln'),
  log('log'),
  sqrt('√');

  const CalcFunction(this.symbol);

  final String symbol;
}

class FunctionToken extends Token {
  const FunctionToken(this.function);

  final CalcFunction function;

  @override
  bool operator ==(Object other) =>
      other is FunctionToken && other.function == function;

  @override
  int get hashCode => function.hashCode;

  @override
  String toString() => 'Function(${function.symbol})';
}

enum Constant {
  pi('π'),
  e('e');

  const Constant(this.symbol);

  final String symbol;
}

class ConstantToken extends Token {
  const ConstantToken(this.constant);

  final Constant constant;

  @override
  bool operator ==(Object other) =>
      other is ConstantToken && other.constant == constant;

  @override
  int get hashCode => constant.hashCode;

  @override
  String toString() => 'Constant(${constant.symbol})';
}

/// What comes after a number: `5!`, `20%`, `3²`.
enum Postfix {
  factorial('!'),
  percent('%'),
  square('²');

  const Postfix(this.symbol);

  final String symbol;
}

class PostfixToken extends Token {
  const PostfixToken(this.postfix);

  final Postfix postfix;

  @override
  bool operator ==(Object other) =>
      other is PostfixToken && other.postfix == postfix;

  @override
  int get hashCode => postfix.hashCode;

  @override
  String toString() => 'Postfix(${postfix.symbol})';
}

class OpenParen extends Token {
  const OpenParen();

  @override
  bool operator ==(Object other) => other is OpenParen;

  @override
  int get hashCode => 40;

  @override
  String toString() => '(';
}

class CloseParen extends Token {
  const CloseParen();

  @override
  bool operator ==(Object other) => other is CloseParen;

  @override
  int get hashCode => 41;

  @override
  String toString() => ')';
}

/// A sum can end here: the token is a number or closes one.
bool endsValue(Token token) =>
    token is NumberToken ||
    token is ValueToken ||
    token is ConstantToken ||
    token is PostfixToken ||
    token is CloseParen;

/// How many brackets are still open at the end of [tokens].
int openParens(List<Token> tokens) {
  var open = 0;
  for (final token in tokens) {
    if (token is OpenParen) open++;
    if (token is CloseParen && open > 0) open--;
  }
  return open;
}
