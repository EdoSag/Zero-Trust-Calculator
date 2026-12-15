import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../app/calculator.dart';
import '../app/settings.dart';
import '../engine/tokens.dart';
import '../l10n/l10n.dart';
import 'display.dart';
import 'history_sheet.dart';
import 'keypad.dart';
import 'settings_page.dart';

/// The one screen of the app: the display and the keys.
class CalculatorHome extends ConsumerStatefulWidget {
  const CalculatorHome({super.key});

  @override
  ConsumerState<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends ConsumerState<CalculatorHome> {
  /// On a phone held upright the function keys are tucked away until
  /// asked for.
  bool _functions = false;

  final FocusNode _focus = FocusNode(debugLabel: 'calculator');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _copy() async {
    final text = ref.read(copyTextProvider);
    if (text == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final copied = context.l10n.copied;
    await Clipboard.setData(ClipboardData(text: text));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(copied)));
  }

  /// A keyboard, where there is one: digits and signs type, Enter is `=`,
  /// Backspace takes one key back and Escape clears.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed) {
      return KeyEventResult.ignored;
    }
    final calc = ref.read(calculatorProvider.notifier);
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      calc.equals();
    } else if (key == LogicalKeyboardKey.backspace) {
      calc.backspace();
    } else if (key == LogicalKeyboardKey.escape ||
        key == LogicalKeyboardKey.delete) {
      calc.clear();
    } else {
      final character = event.character;
      final digit = character == null ? null : int.tryParse(character);
      if (digit != null && character!.length == 1) {
        calc.digit(digit);
        return KeyEventResult.handled;
      }
      switch (character) {
        case '.' || ',':
          calc.point();
        case '+':
          calc.binary(Operator.add);
        case '-' || '−':
          calc.binary(Operator.subtract);
        case '*' || 'x' || 'X' || '×':
          calc.binary(Operator.multiply);
        case '/' || '÷':
          calc.binary(Operator.divide);
        case '^':
          calc.binary(Operator.power);
        case '(':
          calc.openParen();
        case ')':
          calc.closeParen();
        case '%':
          calc.postfix(Postfix.percent);
        case '!':
          calc.postfix(Postfix.factorial);
        case '=':
          calc.equals();
        default:
          return KeyEventResult.ignored;
      }
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final calc = ref.read(calculatorProvider.notifier);
    final angle = ref.watch(angleProvider);
    final canCopy = ref.watch(copyTextProvider) != null;
    void onAngle() => ref.read(angleProvider.notifier).toggle();
    final main = mainKeys(l, calc);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.appTitle),
        actions: [
          IconButton(
            key: const Key('home-copy'),
            tooltip: l.copyAnswer,
            icon: const Icon(Icons.copy_outlined),
            onPressed: canCopy ? _copy : null,
          ),
          IconButton(
            key: const Key('home-history'),
            tooltip: l.historyTooltip,
            icon: const Icon(Icons.history),
            onPressed: () => showHistory(context),
          ),
          IconButton(
            key: const Key('home-settings'),
            tooltip: l.settingsTooltip,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const CalculatorSettingsPage()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Focus(
          focusNode: _focus,
          autofocus: true,
          onKeyEvent: _onKey,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final display = Display(onCopy: _copy);
              // A phone on its side, or a tablet: every key at once, the
              // functions beside the digits.
              final sideBySide =
                  constraints.maxWidth >= 600 &&
                  constraints.maxWidth > constraints.maxHeight * 1.2;
              if (sideBySide) {
                final keysHeight = (constraints.maxHeight - 100).clamp(
                  5 * 36.0,
                  5 * 76.0,
                );
                return Column(
                  children: [
                    Expanded(child: display),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        ZtSpacing.sm,
                        0,
                        ZtSpacing.sm,
                        ZtSpacing.sm,
                      ),
                      child: SizedBox(
                        height: keysHeight,
                        // Functions on the left in Hebrew too, as the
                        // keys themselves do not mirror.
                        child: Row(
                          textDirection: TextDirection.ltr,
                          children: [
                            Expanded(
                              flex: 3,
                              child: KeyGrid(
                                small: true,
                                rows: functionKeys(
                                  l,
                                  calc,
                                  angle: angle,
                                  onAngle: onAngle,
                                  columns: 3,
                                ),
                              ),
                            ),
                            const SizedBox(width: ZtSpacing.sm),
                            Expanded(flex: 4, child: KeyGrid(rows: main)),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              }
              const toggleHeight = 40.0;
              const displayHeight = 132.0;
              final rows = _functions ? 8 : 5;
              final keyHeight =
                  ((constraints.maxHeight -
                              displayHeight -
                              toggleHeight -
                              ZtSpacing.sm) /
                          rows)
                      .clamp(36.0, 76.0);
              return Center(
                child: ConstrainedBox(
                  // On an upright tablet the keys stay a hand wide.
                  constraints: const BoxConstraints(
                    maxWidth: ZtLayout.formWidth,
                  ),
                  child: Column(
                    children: [
                      Expanded(child: display),
                      SizedBox(
                        height: toggleHeight,
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: ZtSpacing.sm,
                            ),
                            child: TextButton.icon(
                              key: const Key('home-functions'),
                              onPressed: () =>
                                  setState(() => _functions = !_functions),
                              icon: Icon(
                                _functions
                                    ? Icons.expand_more
                                    : Icons.expand_less,
                              ),
                              label: Text(
                                _functions ? l.fewerFunctions : l.moreFunctions,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          ZtSpacing.sm,
                          0,
                          ZtSpacing.sm,
                          ZtSpacing.sm,
                        ),
                        child: Column(
                          children: [
                            if (_functions)
                              SizedBox(
                                height: keyHeight * 3,
                                child: KeyGrid(
                                  small: true,
                                  rows: functionKeys(
                                    l,
                                    calc,
                                    angle: angle,
                                    onAngle: onAngle,
                                  ),
                                ),
                              ),
                            SizedBox(
                              height: keyHeight * 5,
                              child: KeyGrid(rows: main),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
