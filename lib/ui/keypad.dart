import 'package:flutter/material.dart';

import '../app/calculator.dart';
import '../engine/tokens.dart';
import '../engine/value.dart';
import '../l10n/l10n.dart';

/// How a key is coloured.
enum KeyStyle { digit, function, operator, clear, equals }

/// One key: what it shows, what a screen reader says, what it does.
class CalcKey {
  const CalcKey({
    required this.id,
    required this.semantics,
    required this.onTap,
    this.label,
    this.icon,
    this.style = KeyStyle.digit,
  }) : assert(label != null || icon != null);

  /// Its widget key is `key-<id>`.
  final String id;
  final String? label;
  final IconData? icon;
  final String semantics;
  final KeyStyle style;
  final VoidCallback onTap;
}

/// The everyday keys, four to a row.
List<List<CalcKey>> mainKeys(AppL10n l, Calculator calc) {
  CalcKey digit(int n) => CalcKey(
    id: '$n',
    label: '$n',
    semantics: '$n',
    onTap: () => calc.digit(n),
  );
  CalcKey binary(String id, Operator op, String semantics) => CalcKey(
    id: id,
    label: op.symbol,
    semantics: semantics,
    style: KeyStyle.operator,
    onTap: () => calc.binary(op),
  );
  return [
    [
      CalcKey(
        id: 'clear',
        label: 'AC',
        semantics: l.keyClear,
        style: KeyStyle.clear,
        onTap: calc.clear,
      ),
      CalcKey(
        id: 'parens',
        label: '( )',
        semantics: l.keyParens,
        style: KeyStyle.function,
        onTap: calc.parens,
      ),
      CalcKey(
        id: 'percent',
        label: '%',
        semantics: l.keyPercent,
        style: KeyStyle.function,
        onTap: () => calc.postfix(Postfix.percent),
      ),
      binary('divide', Operator.divide, l.keyDivide),
    ],
    [
      digit(7),
      digit(8),
      digit(9),
      binary('multiply', Operator.multiply, l.keyMultiply),
    ],
    [
      digit(4),
      digit(5),
      digit(6),
      binary('subtract', Operator.subtract, l.keySubtract),
    ],
    [digit(1), digit(2), digit(3), binary('add', Operator.add, l.keyAdd)],
    [
      digit(0),
      CalcKey(
        id: 'point',
        label: '.',
        semantics: l.keyPoint,
        onTap: calc.point,
      ),
      CalcKey(
        id: 'backspace',
        icon: Icons.backspace_outlined,
        semantics: l.keyBackspace,
        style: KeyStyle.function,
        onTap: calc.backspace,
      ),
      CalcKey(
        id: 'equals',
        label: '=',
        semantics: l.keyEquals,
        style: KeyStyle.equals,
        onTap: calc.equals,
      ),
    ],
  ];
}

/// The twelve function keys, [columns] to a row (4 under the display, 3
/// beside the everyday keys).
List<List<CalcKey>> functionKeys(
  AppL10n l,
  Calculator calc, {
  required AngleUnit angle,
  required VoidCallback onAngle,
  int columns = 4,
}) {
  CalcKey function(String id, CalcFunction f, String semantics) => CalcKey(
    id: id,
    label: f.symbol,
    semantics: semantics,
    style: KeyStyle.function,
    onTap: () => calc.function(f),
  );
  CalcKey other(
    String id,
    String label,
    String semantics,
    VoidCallback onTap,
  ) => CalcKey(
    id: id,
    label: label,
    semantics: semantics,
    style: KeyStyle.function,
    onTap: onTap,
  );
  final root = function('sqrt', CalcFunction.sqrt, l.keySquareRoot);
  final square = other(
    'square',
    'x²',
    l.keySquare,
    () => calc.postfix(Postfix.square),
  );
  final power = other(
    'power',
    '^',
    l.keyPower,
    () => calc.binary(Operator.power),
  );
  final factorial = other(
    'factorial',
    '!',
    l.keyFactorial,
    () => calc.postfix(Postfix.factorial),
  );
  final sin = function('sin', CalcFunction.sin, l.keySin);
  final cos = function('cos', CalcFunction.cos, l.keyCos);
  final tan = function('tan', CalcFunction.tan, l.keyTan);
  final ln = function('ln', CalcFunction.ln, l.keyLn);
  final log = function('log', CalcFunction.log, l.keyLog);
  final pi = other('pi', 'π', l.keyPi, () => calc.constant(Constant.pi));
  final e = other('e', 'e', l.keyE, () => calc.constant(Constant.e));
  final unit = other(
    'angle',
    angle == AngleUnit.degrees ? 'DEG' : 'RAD',
    angle == AngleUnit.degrees
        ? l.angleSwitchToRadians
        : l.angleSwitchToDegrees,
    onAngle,
  );
  return columns == 3
      ? [
          [root, square, power],
          [sin, cos, tan],
          [ln, log, factorial],
          [pi, e, unit],
        ]
      : [
          [root, square, power, factorial],
          [sin, cos, tan, pi],
          [ln, log, e, unit],
        ];
}

/// Rows of keys that share the space they are given.
class KeyGrid extends StatelessWidget {
  const KeyGrid({super.key, required this.rows, this.small = false});

  final List<List<CalcKey>> rows;

  /// Function keys carry smaller labels.
  final bool small;

  @override
  Widget build(BuildContext context) {
    // Digits and signs keep their places in Hebrew too, as on every
    // calculator.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          for (final row in rows)
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final key in row)
                    Expanded(child: _KeyButton(key, small: small)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton(this.spec, {required this.small});

  final CalcKey spec;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = switch (spec.style) {
      KeyStyle.digit => (scheme.surfaceContainerHigh, scheme.onSurface),
      KeyStyle.function => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      KeyStyle.operator => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
      KeyStyle.clear => (scheme.errorContainer, scheme.onErrorContainer),
      KeyStyle.equals => (scheme.secondary, scheme.onSecondary),
    };
    final size = small ? 19.0 : 26.0;
    final icon = spec.icon;
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Semantics(
        container: true,
        button: true,
        label: spec.semantics,
        child: Material(
          color: background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('key-${spec.id}'),
            // The hardware keyboard types into the sum; a key that held
            // the focus would take Enter for itself.
            canRequestFocus: false,
            onTap: spec.onTap,
            child: Center(
              child: ExcludeSemantics(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: icon != null
                        ? Icon(icon, size: size, color: foreground)
                        : Text(
                            spec.label!,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: size,
                              fontWeight: FontWeight.w500,
                              color: foreground,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
