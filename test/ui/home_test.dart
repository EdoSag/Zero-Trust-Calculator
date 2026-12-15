import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_calculator/app/history.dart';
import 'package:zerotrust_calculator/ui/settings_page.dart';

import '../support/app.dart';

/// Every key of the everyday keypad.
const everydayKeys = [
  'clear', 'parens', 'percent', 'divide', //
  '7', '8', '9', 'multiply',
  '4', '5', '6', 'subtract',
  '1', '2', '3', 'add',
  '0', 'point', 'backspace', 'equals',
];

const functionKeyIds = [
  'sqrt', 'square', 'power', 'factorial', //
  'sin', 'cos', 'tan', 'pi',
  'ln', 'log', 'e', 'angle',
];

void main() {
  testWidgets('a calculation from the keys to the answer', (tester) async {
    window(tester, pixel);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    expect(textOf(tester, 'display-main'), '0');
    expect(textOf(tester, 'display-preview'), '');

    await press(tester, ['1', '2', 'add', '3', 'multiply', '4']);
    expect(textOf(tester, 'display-main'), '12 + 3 × 4');
    // The answer so far, before equals.
    expect(textOf(tester, 'display-preview'), '= 24');
    expect(textOf(tester, 'display-top'), '');

    await press(tester, ['equals']);
    expect(textOf(tester, 'display-main'), '24');
    expect(textOf(tester, 'display-top'), '12 + 3 × 4 =');
    expect(textOf(tester, 'display-preview'), '');

    // Carry on from the answer.
    await press(tester, ['divide', '5', 'equals']);
    expect(textOf(tester, 'display-main'), '4.8');
    expect(textOf(tester, 'display-top'), '24 ÷ 5 =');
    expect(tester.takeException(), isNull);
  });

  testWidgets('decimals are exact and thousands are grouped', (tester) async {
    window(tester, pixel);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await press(tester, [
      '0',
      'point',
      '1',
      'add',
      '0',
      'point',
      '2',
      'equals',
    ]);
    expect(textOf(tester, 'display-main'), '0.3');
    await press(tester, ['clear', '1', '2', '3', '4', '5', '6', '7']);
    expect(textOf(tester, 'display-main'), '1,234,567');
    await press(tester, ['backspace']);
    expect(textOf(tester, 'display-main'), '123,456');
    await press(tester, ['clear']);
    expect(textOf(tester, 'display-main'), '0');
  });

  testWidgets('no answer is said in words, and the next key carries on', (
    tester,
  ) async {
    window(tester, pixel);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await press(tester, ['5', 'divide', '0', 'equals']);
    expect(textOf(tester, 'display-error'), 'Cannot divide by zero');
    expect(textOf(tester, 'display-main'), '5 ÷ 0');
    await press(tester, ['backspace', '4']);
    expect(key('display-error'), findsNothing);
    expect(textOf(tester, 'display-preview'), '= 1.25');
  });

  testWidgets('the function keys open, work and close', (tester) async {
    window(tester, pixel);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    expect(key('key-sin'), findsNothing);
    expect(find.text('More functions'), findsOneWidget);

    await tester.tap(key('home-functions'));
    await tester.pumpAndSettle();
    expect(find.text('Fewer functions'), findsOneWidget);
    for (final id in [...everydayKeys, ...functionKeyIds]) {
      expectInsideWindow(tester, key('key-$id'));
    }

    await press(tester, ['sin', '3', '0', 'parens', 'add', 'sqrt', '1', '6']);
    expect(textOf(tester, 'display-main'), 'sin(30) + √(16');
    expect(textOf(tester, 'display-preview'), '= 4.5');
    await press(tester, ['equals']);
    expect(textOf(tester, 'display-main'), '4.5');
    expect(textOf(tester, 'display-top'), 'sin(30) + √(16) =');

    await press(tester, ['clear', '2', 'power', '1', '0', 'equals']);
    expect(textOf(tester, 'display-main'), '1,024');
    await press(tester, ['clear', '5', 'factorial', 'equals']);
    expect(textOf(tester, 'display-main'), '120');
    await press(tester, ['clear', '7', 'square', 'equals']);
    expect(textOf(tester, 'display-main'), '49');
    await press(tester, ['clear', '2', 'pi', 'equals']);
    expect(textOf(tester, 'display-main'), '6.28318530718');
    await press(tester, ['clear', 'log', '1', '0', '0', '0', 'equals']);
    expect(textOf(tester, 'display-main'), '3');
    await press(tester, ['clear', 'ln', 'e', 'equals']);
    expect(textOf(tester, 'display-main'), '1');
    await press(tester, ['clear', '2', '0', '0', 'add', '1', '0', 'percent']);
    expect(textOf(tester, 'display-preview'), '= 220');

    await tester.tap(key('home-functions'));
    await tester.pumpAndSettle();
    expect(key('key-sin'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('degrees and radians, kept for the next time', (tester) async {
    window(tester, pixel);
    final prefs = InMemoryPreferencesStore();
    await tester.pumpWidget(testApp(prefs: prefs));
    await tester.pumpAndSettle();
    await tester.tap(key('home-functions'));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'display-angle'), 'DEG');
    expect(
      find.descendant(of: key('key-angle'), matching: find.text('DEG')),
      findsOneWidget,
    );

    await press(tester, ['sin', '9', '0']);
    expect(textOf(tester, 'display-preview'), '= 1');
    await press(tester, ['angle']);
    expect(textOf(tester, 'display-angle'), 'RAD');
    expect(
      find.descendant(of: key('key-angle'), matching: find.text('RAD')),
      findsOneWidget,
    );
    expect(textOf(tester, 'display-preview'), '= 0.893996663601');
    expect(prefs.values['calculator_angle'], 'radians');

    // A new start reads it back.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(testApp(prefs: prefs));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'display-angle'), 'RAD');
  });

  testWidgets('history: open, use an answer, clear', (tester) async {
    window(tester, pixel);
    final prefs = InMemoryPreferencesStore();
    await tester.pumpWidget(testApp(prefs: prefs));
    await tester.pumpAndSettle();

    await tester.tap(key('home-history'));
    await tester.pumpAndSettle();
    expect(
      textOf(tester, 'history-empty'),
      'Your calculations will appear here.',
    );
    expect(key('history-clear'), findsNothing);
    await tester.tapAt(const Offset(200, 80));
    await tester.pumpAndSettle();

    await press(tester, ['1', 'divide', '3', 'equals']);
    await press(tester, ['clear', '6', 'multiply', '7', 'equals', 'clear']);
    await tester.tap(key('home-history'));
    await tester.pumpAndSettle();
    // Newest first.
    expect(
      tester.getTopLeft(key('history-0')).dy,
      lessThan(tester.getTopLeft(key('history-1')).dy),
    );
    expect(find.text('6 × 7'), findsOneWidget);
    expect(find.text('= 42'), findsOneWidget);
    expect(find.text('1 ÷ 3'), findsOneWidget);
    expect(find.text('= 0.333333333333'), findsOneWidget);

    // A tap puts the answer into the calculation, whole.
    await tester.tap(key('history-1'));
    await tester.pumpAndSettle();
    expect(key('history-1'), findsNothing);
    expect(textOf(tester, 'display-main'), '0.333333333333');
    await press(tester, ['multiply', '3', 'equals']);
    expect(textOf(tester, 'display-main'), '1');

    await tester.tap(key('home-history'));
    await tester.pumpAndSettle();
    await tester.tap(key('history-clear'));
    await tester.pumpAndSettle();
    expect(find.text('Clear history?'), findsOneWidget);
    await tester.tap(key('clear-history-cancel'));
    await tester.pumpAndSettle();
    expect(key('history-0'), findsOneWidget);

    await tester.tap(key('history-clear'));
    await tester.pumpAndSettle();
    await tester.tap(key('clear-history-confirm'));
    await tester.pumpAndSettle();
    expect(key('history-0'), findsNothing);
    expect(key('history-empty'), findsOneWidget);
    expect(prefs.values[History.storageKey], '[]');
    expect(tester.takeException(), isNull);
  });

  testWidgets('copy puts the plain answer on the clipboard', (tester) async {
    window(tester, pixel);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    // Nothing to copy yet.
    expect(tester.widget<IconButton>(key('home-copy')).onPressed, isNull);

    await press(tester, ['1', '2', '3', '4', 'multiply', '1', '0', '0', '0']);
    await press(tester, ['subtract', '2', '0', '0', '0', '0', '0', '0']);
    await press(tester, ['equals']);
    expect(textOf(tester, 'display-main'), '−766,000');
    await tester.tap(key('home-copy'));
    await tester.pumpAndSettle();
    expect(copied, '-766000');
    expect(find.text('Copied'), findsOneWidget);

    // A long press on the answer does the same.
    copied = null;
    await tester.longPress(key('display-main'));
    await tester.pumpAndSettle();
    expect(copied, '-766000');
  });

  testWidgets('a keyboard types into the calculation', (tester) async {
    window(tester, pixel);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    // The key a US keyboard types each sign with; the character is what
    // the app reads.
    const keys = {
      '(': LogicalKeyboardKey.digit9,
      ')': LogicalKeyboardKey.digit0,
      '+': LogicalKeyboardKey.equal,
      '*': LogicalKeyboardKey.digit8,
      '/': LogicalKeyboardKey.slash,
      '=': LogicalKeyboardKey.equal,
      '^': LogicalKeyboardKey.digit6,
      '-': LogicalKeyboardKey.minus,
      '!': LogicalKeyboardKey.digit1,
      '%': LogicalKeyboardKey.digit5,
      ',': LogicalKeyboardKey.comma,
      '.': LogicalKeyboardKey.period,
      'q': LogicalKeyboardKey.keyQ,
    };
    Future<void> typeText(String text) async {
      for (final character in text.split('')) {
        await tester.sendKeyEvent(
          keys[character] ?? LogicalKeyboardKey(character.codeUnitAt(0)),
          character: character,
        );
      }
      await tester.pump();
    }

    await typeText('(2+3)*4');
    expect(textOf(tester, 'display-main'), '(2 + 3) × 4');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(textOf(tester, 'display-main'), '20');
    await typeText('/8=');
    expect(textOf(tester, 'display-main'), '2.5');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(textOf(tester, 'display-main'), '0');
    await typeText('1,5');
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(textOf(tester, 'display-main'), '1.');
    await typeText('5^2-5!%');
    expect(textOf(tester, 'display-main'), '1.5^2 − 5!%');
    // A letter that is no key changes nothing.
    await typeText('q');
    expect(textOf(tester, 'display-main'), '1.5^2 − 5!%');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long calculation keeps its end in sight', (tester) async {
    window(tester, pixel);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    final short = tester.getRect(key('display-main'));
    // Against the right edge, in the window.
    expect(short.right, closeTo(pixel.width - 16, 1));
    for (var i = 0; i < 12; i++) {
      await press(tester, ['1', '2', '3', '4', '5', 'add']);
    }
    await press(tester, ['9']);
    await tester.pumpAndSettle();
    final long = tester.getRect(key('display-main'));
    expect(long.width, greaterThan(pixel.width));
    expect(long.right, closeTo(pixel.width - 16, 1));
    // Smaller than a short one, and still readable.
    expect(long.height, lessThan(short.height));
    expect(
      tester.widget<Text>(key('display-main')).style!.fontSize,
      greaterThanOrEqualTo(22),
    );
    expect(tester.takeException(), isNull);
  });

  for (final (name, size) in [
    ('a phone', pixel),
    ('the smallest phone', smallPhone),
    ('a phone on its side', pixelSideways),
    ('a tablet', tablet),
  ]) {
    for (final locale in [null, hebrew]) {
      testWidgets(
        'every key fits on $name${locale == null ? '' : ' in Hebrew, with large text'}',
        (tester) async {
          window(tester, size);
          await tester.pumpWidget(
            testApp(locale: locale, textScale: locale == null ? 1 : 1.3),
          );
          await tester.pumpAndSettle();
          final sideBySide = size.width > size.height;
          if (!sideBySide) {
            expect(key('key-sin'), findsNothing);
            await tester.tap(key('home-functions'));
            await tester.pumpAndSettle();
          } else {
            // Every key at once, no button to ask for them.
            expect(key('home-functions'), findsNothing);
          }
          for (final id in [...everydayKeys, ...functionKeyIds]) {
            expectInsideWindow(tester, key('key-$id'));
            final rect = tester.getRect(key('key-$id'));
            expect(rect.width, greaterThanOrEqualTo(48), reason: id);
            expect(rect.height, greaterThanOrEqualTo(30), reason: id);
          }
          // Keys keep their places in Hebrew: 7 left of 9, = at the right.
          expect(
            tester.getCenter(key('key-7')).dx,
            lessThan(tester.getCenter(key('key-9')).dx),
          );
          expect(
            tester.getCenter(key('key-equals')).dx,
            greaterThan(tester.getCenter(key('key-0')).dx),
          );

          // A long calculation, an answer and a message, all without an
          // overflow.
          await press(tester, ['1', '2', '3', '4', '5', '6', 'multiply']);
          await press(tester, ['sin', '4', '5', 'parens', 'divide', '7']);
          expectInsideWindow(tester, key('display-preview'));
          await press(tester, ['equals']);
          // The finished calculation scrolls sideways when it is long;
          // its end is in sight.
          final top = tester.getRect(key('display-top'));
          expect(top.top, greaterThanOrEqualTo(0));
          expect(top.right, lessThanOrEqualTo(size.width));
          expect(top.right, greaterThan(size.width / 2));
          await press(tester, ['divide', '0', 'equals']);
          expectInsideWindow(tester, key('display-error'));
          final main = tester.getRect(key('display-main'));
          expect(main.top, greaterThanOrEqualTo(0));
          expect(main.bottom, lessThanOrEqualTo(size.height));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('in Hebrew the calculation still reads left to right', (
    tester,
  ) async {
    window(tester, pixel);
    await tester.pumpWidget(testApp(locale: hebrew));
    await tester.pumpAndSettle();
    expect(find.text('פונקציות נוספות'), findsOneWidget);
    await press(tester, ['2', 'add', '3']);
    expect(textOf(tester, 'display-main'), '2 + 3');
    expect(
      Directionality.of(tester.element(key('display-main'))),
      TextDirection.ltr,
    );
    // Against the right edge, as in English.
    expect(
      tester.getRect(key('display-main')).right,
      closeTo(pixel.width - 16, 1),
    );
    await press(tester, ['divide', '0', 'equals']);
    await press(tester, ['backspace', 'backspace', 'divide', '0', 'equals']);
    expect(textOf(tester, 'display-error'), 'אי אפשר לחלק באפס');

    await tester.tap(key('home-history'));
    await tester.pumpAndSettle();
    expect(find.text('היסטוריה'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark theme draws without trouble', (tester) async {
    window(tester, pixel);
    await tester.pumpWidget(testApp(brightness: Brightness.dark));
    await tester.pumpAndSettle();
    await press(tester, ['7', 'multiply', '6', 'equals']);
    expect(textOf(tester, 'display-main'), '42');
    expect(tester.takeException(), isNull);
  });

  testWidgets('every key says what it is to a screen reader', (tester) async {
    window(tester, pixel);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.tap(key('home-functions'));
    await tester.pumpAndSettle();
    for (final label in [
      'Clear', 'Brackets', 'Percent', 'Divide', 'Multiply', 'Minus', 'Plus', //
      'Equals', 'Decimal point', 'Delete', '7', 'Square root', 'Squared',
      'To the power of', 'Factorial', 'Sine', 'Cosine', 'Tangent', 'Pi',
      'Natural logarithm', 'Logarithm to base ten', "Euler's number",
      'Angles are in degrees. Switch to radians',
    ]) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(isButton: true, hasTapAction: true, label: label),
        reason: label,
      );
    }
    handle.dispose();
  });

  testWidgets('settings opens from the home screen', (tester) async {
    window(tester, pixel);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.tap(key('home-settings'));
    await tester.pumpAndSettle();
    expect(find.byType(CalculatorSettingsPage), findsOneWidget);
  });
}
