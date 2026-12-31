import 'package:zerotrust_calculator/engine/evaluator.dart';
import 'package:zerotrust_calculator/engine/format.dart';
import 'package:zerotrust_calculator/engine/tokens.dart';
import 'package:zerotrust_calculator/engine/value.dart';

/// The tokens of a calculation written out: `2+3×(4−1)`, `sin(30)`, `5!`.
/// Spaces are skipped; `-`, `*` and `/` stand for −, × and ÷.
List<Token> sum(String text) {
  const words = {
    'sin': CalcFunction.sin,
    'cos': CalcFunction.cos,
    'tan': CalcFunction.tan,
    'ln': CalcFunction.ln,
    'log': CalcFunction.log,
    '√': CalcFunction.sqrt,
  };
  const signs = {
    '+': OperatorToken(Operator.add),
    '-': OperatorToken(Operator.subtract),
    '−': OperatorToken(Operator.subtract),
    '*': OperatorToken(Operator.multiply),
    '×': OperatorToken(Operator.multiply),
    '/': OperatorToken(Operator.divide),
    '÷': OperatorToken(Operator.divide),
    '^': OperatorToken(Operator.power),
    '(': OpenParen(),
    ')': CloseParen(),
    '!': PostfixToken(Postfix.factorial),
    '%': PostfixToken(Postfix.percent),
    '²': PostfixToken(Postfix.square),
    'π': ConstantToken(Constant.pi),
    'e': ConstantToken(Constant.e),
  };
  final tokens = <Token>[];
  var at = 0;
  outer:
  while (at < text.length) {
    final rest = text.substring(at);
    if (rest.startsWith(' ')) {
      at++;
      continue;
    }
    final number = RegExp(r'^\d*\.?\d*').firstMatch(rest)!.group(0)!;
    if (number.isNotEmpty) {
      tokens.add(NumberToken(number));
      at += number.length;
      continue;
    }
    for (final MapEntry(:key, :value) in words.entries) {
      if (rest.startsWith(key)) {
        tokens.add(FunctionToken(value));
        at += key.length;
        continue outer;
      }
    }
    final sign = signs[rest[0]];
    if (sign == null) throw ArgumentError('Cannot read "$rest"');
    tokens.add(sign);
    at++;
  }
  return tokens;
}

/// The answer to [text] as the display shows it.
String answer(String text, {AngleUnit angle = AngleUnit.degrees}) =>
    formatValue(evaluate(sum(text), angle: angle));

/// Why [text] has no answer. Null when it has one.
CalcError? errorOf(String text, {AngleUnit angle = AngleUnit.degrees}) {
  try {
    evaluate(sum(text), angle: angle);
    return null;
  } on CalcException catch (e) {
    return e.error;
  }
}
