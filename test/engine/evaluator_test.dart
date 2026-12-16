import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_calculator/engine/evaluator.dart';
import 'package:zerotrust_calculator/engine/tokens.dart';
import 'package:zerotrust_calculator/engine/value.dart';

import '../support/sum.dart';

void main() {
  group('everyday sums', () {
    test('the four operations', () {
      expect(answer('2+3'), '5');
      expect(answer('10−4'), '6');
      expect(answer('6×7'), '42');
      expect(answer('84÷2'), '42');
      expect(answer('7÷2'), '3.5');
    });

    test('× and ÷ come before + and −', () {
      expect(answer('2+3×4'), '14');
      expect(answer('20−8÷4'), '18');
      expect(answer('2×3+4×5'), '26');
    });

    test('from left to right within the same rank', () {
      expect(answer('10−4−3'), '3');
      expect(answer('100÷10÷5'), '2');
      expect(answer('8÷4×2'), '4');
    });

    test('brackets', () {
      expect(answer('(2+3)×4'), '20');
      expect(answer('2×(3+(4−1))'), '12');
      expect(answer('((7))'), '7');
    });

    test('brackets left open are closed at the end', () {
      expect(answer('2×(3+4'), '14');
      expect(answer('((1+2)×(3+4'), '21');
      expect(answer('√(16'), '4');
    });

    test('decimals stay exact', () {
      expect(answer('0.1+0.2'), '0.3');
      expect(answer('1.1×1.1'), '1.21');
      expect(answer('0.3−0.1'), '0.2');
      expect(answer('1÷3×3'), '1');
      expect(answer('5.'), '5');
    });

    test('a leading minus', () {
      expect(answer('−5+3'), '−2');
      expect(answer('2×−3'), '−6');
      expect(answer('(−4)×(−2)'), '8');
      expect(answer('−−5'), '5');
      expect(answer('6÷−4'), '−1.5');
    });

    test('two values side by side are multiplied', () {
      expect(answer('2(3+4)'), '14');
      expect(answer('(1+2)(3+4)'), '21');
      expect(answer('2π'), '6.28318530718');
      expect(answer('2sin(30)'), '1');
      expect(answer('3!2'), '12');
    });
  });

  group('percent', () {
    test('added to or taken off a number, it is a share of that number', () {
      expect(answer('200+10%'), '220');
      expect(answer('200−10%'), '180');
      expect(answer('80+25%'), '100');
      expect(answer('59.99−15%'), '50.9915');
    });

    test('anywhere else it is a hundredth', () {
      expect(answer('50%'), '0.5');
      expect(answer('200×10%'), '20');
      expect(answer('50÷20%'), '250');
      expect(answer('10%+5'), '5.1');
      expect(answer('200+10%×2'), '200.2');
      expect(answer('200+(10%)'), '200.1');
    });

    test('one after another, each on the running total', () {
      expect(answer('100+10%+10%'), '121');
      expect(answer('100+10%−10%'), '99');
    });
  });

  group('powers and roots', () {
    test('whole powers are exact', () {
      expect(answer('2^10'), '1,024');
      expect(answer('2^−2'), '0.25');
      expect(answer('1.5^2'), '2.25');
      expect(answer('5²'), '25');
      expect(answer('0^0'), '1');
      expect(answer('(2÷3)^3×27'), '8');
    });

    test('a power comes before a leading minus, and reads from the right', () {
      expect(answer('−3²'), '−9');
      expect(answer('(−3)²'), '9');
      expect(answer('−2^2'), '−4');
      expect(answer('2^3^2'), '512');
      expect(answer('2×3^2'), '18');
    });

    test('roots', () {
      expect(answer('√(16)'), '4');
      expect(answer('√(2.25)'), '1.5');
      expect(answer('√(2)'), '1.41421356237');
      expect(answer('√(2)×√(2)'), '2');
      expect(answer('√(2)×√(2)−2'), '0');
      expect(answer('4^0.5'), '2');
      expect(answer('8^(1÷3)'), '2');
      expect(answer('(−8)^(1÷3)'), '−2');
      expect(answer('2^0.5'), '1.41421356237');
    });

    test('no answer', () {
      expect(errorOf('√(−4)'), CalcError.domain);
      expect(errorOf('(−4)^0.5'), CalcError.domain);
      expect(errorOf('(−8)^(1÷4)'), CalcError.domain);
      expect(errorOf('0^−1'), CalcError.divideByZero);
    });

    test('huge powers do not hang or run out of memory', () {
      expect(answer('10^600'), '1E600');
      expect(errorOf('10^999999'), CalcError.tooLarge);
      expect(errorOf('9^9^9^9'), CalcError.tooLarge);
      expect(answer('0.5^2000'), '8.70980981622E−603');
    });
  });

  group('factorial', () {
    test('whole numbers from 0 up', () {
      expect(answer('0!'), '1');
      expect(answer('5!'), '120');
      expect(answer('10!'), '3,628,800');
      expect(answer('3!!'), '720');
      expect(answer('20!'), '2.43290200818E18');
      expect(answer('170!'), '7.25741561531E306');
      expect(answer('√(16)!'), '24');
    });

    test('no answer', () {
      expect(errorOf('2.5!'), CalcError.notWholeNumber);
      expect(errorOf('(−3)!'), CalcError.notWholeNumber);
      expect(errorOf('171!'), CalcError.tooLarge);
      expect(errorOf('π!'), CalcError.notWholeNumber);
    });
  });

  group('trigonometry', () {
    test('in degrees, exact where the answer is a fraction', () {
      expect(answer('sin(30)'), '0.5');
      expect(answer('sin(90)'), '1');
      expect(answer('sin(180)'), '0');
      expect(answer('sin(270)'), '−1');
      expect(answer('sin(−30)'), '−0.5');
      expect(answer('sin(750)'), '0.5');
      expect(answer('cos(0)'), '1');
      expect(answer('cos(60)'), '0.5');
      expect(answer('cos(90)'), '0');
      expect(answer('cos(180)'), '−1');
      expect(answer('tan(45)'), '1');
      expect(answer('tan(135)'), '−1');
      expect(answer('tan(180)'), '0');
      expect(answer('sin(30)+sin(30)'), '1');
    });

    test('in degrees, anywhere else', () {
      expect(answer('sin(45)'), '0.707106781187');
      expect(answer('cos(45)'), '0.707106781187');
      expect(answer('tan(60)'), '1.73205080757');
      expect(answer('sin(45)²+cos(45)²'), '1');
      expect(answer('sin(0.5)'), '0.00872653549837');
    });

    test('in degrees, huge angles keep every digit of the angle', () {
      // 10^20 + 1 degrees is 281°; as a double it would be 280°.
      expect(answer('sin(10^20+1)'), '−0.981627183448');
      expect(answer('cos(10^20+1)'), '0.190808995377');
      expect(answer('tan(10^20+1)'), '−5.14455401597');
      expect(answer('sin(−(10^20+1))'), '0.981627183448');
      expect(answer('sin(10^20+0.5)'), '−0.983254907564');
    });

    test('in radians', () {
      const rad = AngleUnit.radians;
      expect(answer('sin(π)', angle: rad), '0');
      expect(answer('cos(π)', angle: rad), '−1');
      expect(answer('sin(π÷2)', angle: rad), '1');
      expect(answer('sin(π÷6)', angle: rad), '0.5');
      expect(answer('tan(π÷4)', angle: rad), '1');
      expect(answer('sin(1)', angle: rad), '0.841470984808');
      expect(answer('sin(30)', angle: rad), '−0.988031624093');
    });

    test('tan has no answer straight up', () {
      expect(errorOf('tan(90)'), CalcError.domain);
      expect(errorOf('tan(270)'), CalcError.domain);
      expect(errorOf('tan(−90)'), CalcError.domain);
      expect(errorOf('tan(π÷2)', angle: AngleUnit.radians), CalcError.domain);
    });
  });

  group('logarithms', () {
    test('exact at the powers of ten and at 1', () {
      expect(answer('log(1000)'), '3');
      expect(answer('log(0.01)'), '−2');
      expect(answer('log(1)'), '0');
      expect(answer('ln(1)'), '0');
    });

    test('anywhere else', () {
      expect(answer('ln(e)'), '1');
      expect(answer('ln(10)'), '2.30258509299');
      expect(answer('log(2)'), '0.301029995664');
      expect(answer('ln(e^3)'), '3');
      expect(answer('log(10^600×2)'), '600.301029996');
    });

    test('no answer at zero and below', () {
      expect(errorOf('ln(0)'), CalcError.domain);
      expect(errorOf('ln(−1)'), CalcError.domain);
      expect(errorOf('log(0)'), CalcError.domain);
      expect(errorOf('log(−10)'), CalcError.domain);
    });
  });

  group('constants', () {
    test('π and e', () {
      expect(answer('π'), '3.14159265359');
      expect(answer('e'), '2.71828182846');
      expect(answer('π−π'), '0');
      expect(answer('2πe'), '17.0794684453');
    });
  });

  group('no answer', () {
    test('division by zero', () {
      expect(errorOf('5÷0'), CalcError.divideByZero);
      expect(errorOf('5÷(2−2)'), CalcError.divideByZero);
      expect(errorOf('0÷0'), CalcError.divideByZero);
      expect(errorOf('1÷sin(180)'), CalcError.divideByZero);
    });

    test('a calculation that is not finished', () {
      expect(errorOf(''), CalcError.incomplete);
      expect(errorOf('2+'), CalcError.incomplete);
      expect(errorOf('2×('), CalcError.incomplete);
      expect(errorOf('sin('), CalcError.incomplete);
      expect(errorOf('−'), CalcError.incomplete);
      expect(errorOf('2^'), CalcError.incomplete);
    });

    test('keys that do not make a calculation', () {
      expect(errorOf('2×÷3'), CalcError.syntax);
      expect(errorOf('()'), CalcError.syntax);
      expect(errorOf('2+)'), CalcError.syntax);
      expect(errorOf('(2+3))'), CalcError.syntax);
      expect(errorOf('%'), CalcError.syntax);
      expect(errorOf('!5'), CalcError.syntax);
      expect(
        evaluateOrError(const [FunctionToken(CalcFunction.sin)]),
        CalcError.incomplete,
      );
      expect(
        evaluateOrError(const [
          FunctionToken(CalcFunction.sin),
          NumberToken('3'),
        ]),
        CalcError.syntax,
      );
      expect(evaluateOrError(const [NumberToken('.')]), CalcError.syntax);
    });

    test('brackets nested past any use stop cleanly', () {
      final deep = [
        for (var i = 0; i < 5000; i++) const OpenParen(),
        const NumberToken('1'),
      ];
      expect(evaluateOrError(deep), CalcError.syntax);
    });

    test('tryEvaluate gives null and never throws', () {
      expect(tryEvaluate(sum('2+')), isNull);
      expect(tryEvaluate(sum('1÷0')), isNull);
      expect(tryEvaluate(const []), isNull);
      expect(tryEvaluate(sum('2+2')), CalcValue.fromInt(4));
    });
  });

  group('a carried answer', () {
    test('keeps every digit, not the rounded text', () {
      final third = evaluate(sum('1÷3'));
      expect(
        evaluate([
          ValueToken(third),
          const OperatorToken(Operator.multiply),
          const NumberToken('3'),
        ]),
        CalcValue.fromInt(1),
      );
    });

    test('is written to the history and read back whole', () {
      for (final text in ['1÷3', '√(2)', '−22÷7', '10^600', '0']) {
        final value = evaluate(sum(text));
        expect(CalcValue.tryDecode(value.encode()), value, reason: text);
      }
      expect(CalcValue.tryDecode('~NaN'), isNull);
      expect(CalcValue.tryDecode('~Infinity'), isNull);
      expect(CalcValue.tryDecode('1/0'), isNull);
      expect(CalcValue.tryDecode('nonsense'), isNull);
      expect(CalcValue.tryDecode(''), isNull);
    });
  });
}

CalcError? evaluateOrError(List<Token> tokens) {
  try {
    evaluate(tokens);
    return null;
  } on CalcException catch (e) {
    return e.error;
  }
}
