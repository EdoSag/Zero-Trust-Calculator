import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_calculator/app/calculator.dart';
import 'package:zerotrust_calculator/app/history.dart';
import 'package:zerotrust_calculator/app/settings.dart';
import 'package:zerotrust_calculator/engine/format.dart';
import 'package:zerotrust_calculator/engine/tokens.dart';
import 'package:zerotrust_calculator/engine/value.dart';

import '../support/app.dart';

/// Presses keys written as text: digits and `.`, `+ − × ÷ ^`, `( )` as
/// typed on a keyboard, `p` for the one bracket key, `! % ²`, `=`, `<`
/// for backspace, `C` for clear, `π`, `e`, and `s c t n l r` for sin,
/// cos, tan, ln, log and √.
void type(ProviderContainer container, String keys) {
  final calc = container.read(calculatorProvider.notifier);
  for (final k in keys.split('')) {
    switch (k) {
      case '.':
        calc.point();
      case '+':
        calc.binary(Operator.add);
      case '−' || '-':
        calc.binary(Operator.subtract);
      case '×':
        calc.binary(Operator.multiply);
      case '÷':
        calc.binary(Operator.divide);
      case '^':
        calc.binary(Operator.power);
      case '(':
        calc.openParen();
      case ')':
        calc.closeParen();
      case 'p':
        calc.parens();
      case '!':
        calc.postfix(Postfix.factorial);
      case '%':
        calc.postfix(Postfix.percent);
      case '²':
        calc.postfix(Postfix.square);
      case '=':
        calc.equals();
      case '<':
        calc.backspace();
      case 'C':
        calc.clear();
      case 'π':
        calc.constant(Constant.pi);
      case 'e':
        calc.constant(Constant.e);
      case 's':
        calc.function(CalcFunction.sin);
      case 'c':
        calc.function(CalcFunction.cos);
      case 't':
        calc.function(CalcFunction.tan);
      case 'n':
        calc.function(CalcFunction.ln);
      case 'l':
        calc.function(CalcFunction.log);
      case 'r':
        calc.function(CalcFunction.sqrt);
      default:
        calc.digit(int.parse(k));
    }
  }
}

/// What the main line shows after [keys].
String shown(String keys) {
  final container = testContainer();
  type(container, keys);
  return formatTokens(container.read(calculatorProvider).tokens);
}

void main() {
  group('numbers', () {
    test('digits and one decimal point', () {
      expect(shown('123'), '123');
      expect(shown('1234.5'), '1,234.5');
      expect(shown('1.2.3'), '1.23');
      expect(shown('.5'), '0.5');
      expect(shown('2+.5'), '2 + 0.5');
    });

    test('no leading zeros', () {
      expect(shown('007'), '7');
      expect(shown('0.07'), '0.07');
      expect(shown('0'), '0');
    });

    test('fifteen digits at most', () {
      expect(shown('12345678901234567890'), '123,456,789,012,345');
      expect(shown('1234567.890123456789'), '1,234,567.89012345');
      expect(shown('123456789012345.'), '123,456,789,012,345');
    });
  });

  group('operators', () {
    test('a second operator takes the place of the first', () {
      expect(shown('2+×3'), '2 × 3');
      expect(shown('2×÷+−3'), '2 − 3');
      expect(shown('2+−3'), '2 − 3');
    });

    test('a minus after ×, ÷ or ^ is a sign', () {
      expect(shown('2×−3'), '2 × −3');
      expect(shown('2÷−3'), '2 ÷ −3');
      expect(shown('2^−3'), '2^−3');
      // And the next operator takes both away.
      expect(shown('2×−+3'), '2 + 3');
    });

    test('at the start and after a bracket only a minus can stand', () {
      expect(shown('+'), '');
      expect(shown('×5'), '5');
      expect(shown('−5'), '−5');
      expect(shown('(×'), '(');
      expect(shown('(−2'), '(−2');
      expect(shown('−+'), '');
      expect(shown('(−×'), '(');
    });
  });

  group('brackets', () {
    test('the one key opens, then closes when it can', () {
      expect(shown('p2+3p'), '(2 + 3)');
      expect(shown('2×p3+4p'), '2 × (3 + 4)');
      expect(shown('pp2pp'), '((2))');
      expect(shown('p2+p'), '(2 + (');
      expect(shown('2p'), '2(');
    });

    test('a closing bracket needs an open one and a value before it', () {
      expect(shown(')'), '');
      expect(shown('2)'), '2');
      expect(shown('(2+)'), '(2 + ');
      expect(shown('(2))'), '(2)');
    });
  });

  group('functions and the rest', () {
    test('a function comes with its bracket', () {
      expect(shown('s30'), 'sin(30');
      expect(shown('r16)'), '√(16)');
      expect(shown('2l100'), '2log(100');
    });

    test('!, % and ² need a value before them', () {
      expect(shown('!'), '');
      expect(shown('5!'), '5!');
      expect(shown('2+%'), '2 + ');
      expect(shown('20%'), '20%');
      expect(shown('(3)²'), '(3)²');
    });

    test('a digit after π, ), ! or % gets a times sign', () {
      expect(shown('π2'), 'π × 2');
      expect(shown('(2)3'), '(2) × 3');
      expect(shown('5!2'), '5! × 2');
      expect(shown('5%.5'), '5% × 0.5');
      expect(shown('2π'), '2π');
    });
  });

  group('backspace and clear', () {
    test('one key back', () {
      expect(shown('123<'), '12');
      expect(shown('1.5<<'), '1');
      expect(shown('2+<'), '2');
      expect(shown('2+3<<<'), '');
      expect(shown('<'), '');
    });

    test('a function goes with its bracket', () {
      expect(shown('2+s<'), '2 + ');
      expect(shown('s3<<'), '');
      expect(shown('(<'), '');
    });

    test('clear empties everything', () {
      final container = testContainer();
      type(container, '2+3=C');
      expect(container.read(calculatorProvider), const CalculatorState());
    });
  });

  group('equals', () {
    test('the answer takes the place of the calculation', () {
      final container = testContainer();
      type(container, '2+3×4=');
      final state = container.read(calculatorProvider);
      expect(formatTokens(state.tokens), '14');
      expect(state.answered, '2 + 3 × 4');
      expect(state.justAnswered, isTrue);
      expect(state.error, isNull);
    });

    test('open brackets are closed in what is shown and kept', () {
      final container = testContainer();
      type(container, '2×(3+4=');
      expect(container.read(calculatorProvider).answered, '2 × (3 + 4)');
      expect(container.read(historyProvider).single.expression, '2 × (3 + 4)');
    });

    test('an operator carries on from the answer, whole', () {
      final container = testContainer();
      type(container, '1÷3=×3=');
      final state = container.read(calculatorProvider);
      expect(formatTokens(state.tokens), '1');
      expect(state.answered, '0.333333333333 × 3');
    });

    test('!, % and ² carry on from the answer too', () {
      expect(shown('3=!'), '3!');
      expect(shown('2+3=²='), '25');
    });

    test('a digit, a function or a bracket starts a new calculation', () {
      expect(shown('2+3=7'), '7');
      expect(shown('2+3=.5'), '0.5');
      expect(shown('2+3=s'), 'sin(');
      expect(shown('2+3=π'), 'π');
      expect(shown('2+3=p'), '(');
      expect(shown('2+3=('), '(');
    });

    test('backspace after an answer clears it', () {
      final container = testContainer();
      type(container, '2+3=<');
      expect(container.read(calculatorProvider), const CalculatorState());
    });

    test('a second equals does nothing, and neither does one on nothing', () {
      final container = testContainer();
      type(container, '=');
      expect(container.read(calculatorProvider), const CalculatorState());
      type(container, '2+3==');
      expect(formatTokens(container.read(calculatorProvider).tokens), '5');
      expect(container.read(historyProvider), hasLength(1));
    });

    test('no answer: the calculation stays, with the reason', () {
      final container = testContainer();
      type(container, '5÷0=');
      var state = container.read(calculatorProvider);
      expect(state.error, CalcError.divideByZero);
      expect(formatTokens(state.tokens), '5 ÷ 0');
      expect(state.justAnswered, isFalse);
      expect(container.read(historyProvider), isEmpty);
      // The next key takes the reason away and carries on.
      type(container, '<2=');
      state = container.read(calculatorProvider);
      expect(state.error, isNull);
      expect(formatTokens(state.tokens), '2.5');
    });

    test('each reason', () {
      CalcError? after(String keys) {
        final container = testContainer();
        type(container, keys);
        return container.read(calculatorProvider).error;
      }

      expect(after('2+='), CalcError.incomplete);
      expect(after('r−4='), CalcError.domain);
      expect(after('2.5!='), CalcError.notWholeNumber);
      expect(after('171!='), CalcError.tooLarge);
      expect(after('t90='), CalcError.domain);
    });

    test('the angle unit in Settings is the one used', () async {
      final container = testContainer();
      type(container, 's30=');
      expect(formatTokens(container.read(calculatorProvider).tokens), '0.5');
      await container.read(angleProvider.notifier).toggle();
      type(container, 's30=');
      expect(
        formatTokens(container.read(calculatorProvider).tokens),
        '−0.988031624093',
      );
    });
  });

  group('the answer so far', () {
    String? preview(String keys) {
      final container = testContainer();
      type(container, keys);
      return container.read(previewProvider);
    }

    test('shows once there is something to work out', () {
      expect(preview(''), isNull);
      expect(preview('12'), isNull);
      expect(preview('12+'), isNull);
      expect(preview('12+3'), '15');
      expect(preview('2×(3+4'), '14');
      expect(preview('π'), '3.14159265359');
      expect(preview('5!'), '120');
    });

    test('is not shown when there is no answer, or after equals', () {
      expect(preview('5÷0'), isNull);
      expect(preview('2+3='), isNull);
      expect(preview('5÷0='), isNull);
    });

    test('follows the angle unit', () async {
      final container = testContainer();
      type(container, 's90');
      expect(container.read(previewProvider), '1');
      await container.read(angleProvider.notifier).toggle();
      expect(container.read(previewProvider), '0.893996663601');
    });
  });

  group('copy', () {
    String? copy(String keys) {
      final container = testContainer();
      type(container, keys);
      return container.read(copyTextProvider);
    }

    test('the answer as a plain number', () {
      expect(copy('1234×1000='), '1234000');
      expect(copy('2−5='), '-3');
      expect(copy('1234+1'), '1235');
    });

    test('nothing to copy without an answer', () {
      expect(copy(''), isNull);
      expect(copy('12'), isNull);
      expect(copy('5÷0='), isNull);
    });
  });

  group('an answer from the history', () {
    test('goes into the calculation whole', () {
      final container = testContainer();
      final third = CalcValue.fromInt(1) / CalcValue.fromInt(3);
      type(container, '3×');
      container.read(calculatorProvider.notifier).use(third);
      type(container, '=');
      expect(formatTokens(container.read(calculatorProvider).tokens), '1');
    });

    test('gets a times sign after a value, and starts anew after equals', () {
      final container = testContainer();
      final calc = container.read(calculatorProvider.notifier);
      type(container, '2');
      calc.use(CalcValue.fromInt(7));
      expect(formatTokens(container.read(calculatorProvider).tokens), '2 × 7');
      type(container, '=');
      calc.use(CalcValue.fromInt(9));
      expect(formatTokens(container.read(calculatorProvider).tokens), '9');
      type(container, '1');
      expect(formatTokens(container.read(calculatorProvider).tokens), '9 × 1');
    });
  });
}
