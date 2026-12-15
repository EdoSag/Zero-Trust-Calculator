import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../engine/evaluator.dart';
import '../engine/format.dart';
import '../engine/tokens.dart';
import '../engine/value.dart';
import 'history.dart';
import 'settings.dart';

/// What the display shows.
class CalculatorState {
  const CalculatorState({this.tokens = const [], this.answered, this.error});

  /// The sum being typed. After `=` it is the answer alone, ready to be
  /// carried into the next sum.
  final List<Token> tokens;

  /// Set after `=`: the sum that was worked out, shown above its answer.
  final String? answered;

  /// Set when `=` found no answer. Gone with the next key.
  final CalcError? error;

  bool get justAnswered => answered != null;

  @override
  bool operator ==(Object other) =>
      other is CalculatorState &&
      other.answered == answered &&
      other.error == error &&
      _same(other.tokens, tokens);

  static bool _same(List<Token> a, List<Token> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(Object.hashAll(tokens), answered, error);
}

/// The keys. Each one changes the sum in a way that keeps it a sum: an
/// operator replaces the one before it, a bracket only closes when one is
/// open, a second decimal point is ignored.
class Calculator extends Notifier<CalculatorState> {
  /// Longer numbers than this cannot be typed. Answers are still worked
  /// out exactly, whatever their length.
  static const maxDigits = 15;

  @override
  CalculatorState build() => const CalculatorState();

  /// The sum to carry on with. After `=`, a key that starts a value
  /// starts a new sum, and a key that needs a value before it carries on
  /// from the answer.
  List<Token> _sum({required bool startsValue}) =>
      state.justAnswered && startsValue ? [] : [...state.tokens];

  void _show(List<Token> tokens) =>
      state = CalculatorState(tokens: List.unmodifiable(tokens));

  /// After an answer, a bracket, π or `!`, a digit needs a times sign to
  /// be readable: `π × 2`, not `π2`.
  static void _timesBeforeDigit(List<Token> tokens) {
    if (tokens.isNotEmpty &&
        tokens.last is! NumberToken &&
        endsValue(tokens.last)) {
      tokens.add(const OperatorToken(Operator.multiply));
    }
  }

  /// A key from 0 to 9.
  void digit(int digit) {
    assert(digit >= 0 && digit <= 9);
    final tokens = _sum(startsValue: true);
    final last = tokens.isEmpty ? null : tokens.last;
    if (last is NumberToken) {
      if (last.digits >= maxDigits) return;
      // No leading zeros: 0 then 5 is 5.
      tokens.last = NumberToken(
        last.text == '0' ? '$digit' : '${last.text}$digit',
      );
    } else {
      _timesBeforeDigit(tokens);
      tokens.add(NumberToken('$digit'));
    }
    _show(tokens);
  }

  void point() {
    final tokens = _sum(startsValue: true);
    final last = tokens.isEmpty ? null : tokens.last;
    if (last is NumberToken) {
      if (last.hasPoint || last.digits >= maxDigits) return;
      tokens.last = NumberToken('${last.text}.');
    } else {
      _timesBeforeDigit(tokens);
      tokens.add(const NumberToken('0.'));
    }
    _show(tokens);
  }

  /// +, −, ×, ÷ or ^.
  void binary(Operator op) {
    final tokens = _sum(startsValue: false);
    final minus = op == Operator.subtract;
    if (tokens.isNotEmpty && tokens.last is OperatorToken) {
      final before = (tokens.last as OperatorToken).op;
      // A minus after ×, ÷ or ^ is a sign: 2 × −3.
      final sign =
          minus &&
          (before == Operator.multiply ||
              before == Operator.divide ||
              before == Operator.power);
      if (!sign) {
        // Any other operator takes the place of the one before it (and
        // of its sign).
        while (tokens.isNotEmpty && tokens.last is OperatorToken) {
          tokens.removeLast();
        }
      }
    }
    // At the start and right after a bracket only a minus can stand.
    if ((tokens.isEmpty || tokens.last is OpenParen) && !minus) {
      if (!_sameAsShown(tokens)) _show(tokens);
      return;
    }
    tokens.add(OperatorToken(op));
    _show(tokens);
  }

  bool _sameAsShown(List<Token> tokens) =>
      CalculatorState(tokens: tokens) == state;

  /// sin, cos, tan, ln, log or √, with its opening bracket.
  void function(CalcFunction function) {
    final tokens = _sum(startsValue: true)
      ..add(FunctionToken(function))
      ..add(const OpenParen());
    _show(tokens);
  }

  void constant(Constant constant) {
    final tokens = _sum(startsValue: true)..add(ConstantToken(constant));
    _show(tokens);
  }

  /// `!`, `%` or `²`, which need a value before them.
  void postfix(Postfix postfix) {
    final tokens = _sum(startsValue: false);
    if (tokens.isEmpty || !endsValue(tokens.last)) return;
    tokens.add(PostfixToken(postfix));
    _show(tokens);
  }

  /// The one bracket key: it closes a bracket when one is open and the
  /// sum can end there, and opens one otherwise.
  void parens() {
    final tokens = state.tokens;
    if (!state.justAnswered &&
        openParens(tokens) > 0 &&
        endsValue(tokens.last)) {
      closeParen();
    } else {
      openParen();
    }
  }

  void openParen() {
    final tokens = _sum(startsValue: true)..add(const OpenParen());
    _show(tokens);
  }

  void closeParen() {
    final tokens = _sum(startsValue: false);
    if (openParens(tokens) == 0 || !endsValue(tokens.last)) return;
    tokens.add(const CloseParen());
    _show(tokens);
  }

  /// An answer from the history, put into the sum whole.
  void use(CalcValue value) {
    final tokens = _sum(startsValue: true);
    if (tokens.isNotEmpty && endsValue(tokens.last)) {
      tokens.add(const OperatorToken(Operator.multiply));
    }
    tokens.add(ValueToken(value));
    _show(tokens);
  }

  /// Takes back the last key. After `=` it clears the answer.
  void backspace() {
    if (state.justAnswered || state.tokens.isEmpty) {
      clear();
      return;
    }
    final tokens = [...state.tokens];
    final last = tokens.removeLast();
    if (last is NumberToken && last.text.length > 1) {
      tokens.add(NumberToken(last.text.substring(0, last.text.length - 1)));
    } else if (last is OpenParen &&
        tokens.isNotEmpty &&
        tokens.last is FunctionToken) {
      // sin( goes as one key, as it came.
      tokens.removeLast();
    }
    _show(tokens);
  }

  void clear() => state = const CalculatorState();

  /// Works the sum out. The answer takes the sum's place and goes to the
  /// history; with no answer the sum stays and [CalculatorState.error]
  /// says why.
  void equals() {
    if (state.justAnswered || state.tokens.isEmpty) return;
    // Close what is still open, so the history shows the sum that was
    // worked out.
    final tokens = [
      ...state.tokens,
      for (var i = openParens(state.tokens); i > 0; i--) const CloseParen(),
    ];
    final CalcValue value;
    try {
      value = evaluate(tokens, angle: ref.read(angleProvider));
    } on CalcException catch (e) {
      state = CalculatorState(tokens: state.tokens, error: e.error);
      return;
    }
    final expression = formatTokens(tokens);
    state = CalculatorState(
      tokens: List.unmodifiable([ValueToken(value)]),
      answered: expression,
    );
    // A number alone is not a sum worth keeping.
    final only = tokens.length == 1 ? tokens.single : null;
    if (only is NumberToken || only is ValueToken) return;
    ref
        .read(historyProvider.notifier)
        .add(HistoryEntry(expression: expression, value: value));
  }
}

final calculatorProvider = NotifierProvider<Calculator, CalculatorState>(
  Calculator.new,
);

/// The answer so far, shown under the sum while it is typed. Null when
/// there is nothing to work out yet or no answer.
final previewProvider = Provider<String?>((ref) {
  final state = ref.watch(calculatorProvider);
  if (state.justAnswered || state.error != null) return null;
  final tokens = state.tokens;
  if (tokens.isEmpty) return null;
  if (tokens.length == 1 &&
      (tokens.single is NumberToken || tokens.single is ValueToken)) {
    return null;
  }
  final value = tryEvaluate(tokens, angle: ref.watch(angleProvider));
  return value == null ? null : formatValue(value);
});

/// What "Copy" puts on the clipboard: the answer after `=`, or the answer
/// so far while typing. Null when there is neither.
final copyTextProvider = Provider<String?>((ref) {
  final state = ref.watch(calculatorProvider);
  final shown = state.justAnswered
      ? formatTokens(state.tokens)
      : ref.watch(previewProvider);
  return shown == null ? null : plainNumber(shown);
});
