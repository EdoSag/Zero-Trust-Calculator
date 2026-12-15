import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_calculator/app/calculator.dart';
import 'package:zerotrust_calculator/app/history.dart';
import 'package:zerotrust_calculator/app/settings.dart';
import 'package:zerotrust_calculator/engine/value.dart';

import '../support/app.dart';
import 'calculator_test.dart' show type;

/// A store that answers only when the test lets it.
class SlowStore extends InMemoryPreferencesStore {
  final Completer<void> gate = Completer<void>();

  @override
  Future<String?> read(String key) async {
    await gate.future;
    return super.read(key);
  }
}

/// A store that is broken.
class BrokenStore implements PreferencesStore {
  @override
  Future<String?> read(String key) async => throw StateError('no keystore');

  @override
  Future<void> write(String key, String value) async =>
      throw StateError('no keystore');
}

HistoryEntry entry(String expression, int value) =>
    HistoryEntry(expression: expression, value: CalcValue.fromInt(value));

void main() {
  test('finished calculations are kept, newest first', () async {
    final prefs = InMemoryPreferencesStore();
    final container = testContainer(prefs: prefs);
    type(container, '2+3=');
    type(container, '6×7=');
    final history = container.read(historyProvider);
    expect([for (final e in history) e.expression], ['6 × 7', '2 + 3']);
    expect([for (final e in history) e.result], ['42', '5']);
    await pumpEventQueue();
    expect(History.decode(prefs.values[History.storageKey]!), history);
  });

  test('a number alone is not kept', () {
    final container = testContainer();
    type(container, '5=');
    type(container, '2+3==');
    expect(container.read(historyProvider), hasLength(1));
  });

  test('they are there again when the app opens', () async {
    final prefs = InMemoryPreferencesStore();
    final first = testContainer(prefs: prefs);
    type(first, '1÷3=');
    await pumpEventQueue();

    final second = testContainer(prefs: prefs);
    second.read(historyProvider);
    await second.read(historyProvider.notifier).loaded;
    final history = second.read(historyProvider);
    expect(history.single.expression, '1 ÷ 3');
    // Whole, not as the rounded text.
    type(second, 'C');
    second.read(calculatorProvider.notifier).use(history.single.value);
    type(second, '×3=');
    expect(second.read(historyProvider).first.result, '1');
  });

  test('the hundred newest are kept', () async {
    final prefs = InMemoryPreferencesStore();
    final container = testContainer(prefs: prefs);
    final history = container.read(historyProvider.notifier);
    for (var i = 0; i < 105; i++) {
      await history.add(entry('$i + 0', i));
    }
    final kept = container.read(historyProvider);
    expect(kept, hasLength(100));
    expect(kept.first.expression, '104 + 0');
    expect(kept.last.expression, '5 + 0');
    expect(History.decode(prefs.values[History.storageKey]!), hasLength(100));
  });

  test('clear forgets them on the device too', () async {
    final prefs = InMemoryPreferencesStore();
    final container = testContainer(prefs: prefs);
    type(container, '2+3=');
    await pumpEventQueue();
    await container.read(historyProvider.notifier).clear();
    expect(container.read(historyProvider), isEmpty);
    expect(prefs.values[History.storageKey], '[]');
  });

  test('with "Keep history" off nothing is kept or written', () async {
    final prefs = InMemoryPreferencesStore();
    final container = testContainer(prefs: prefs);
    await container.read(keepHistoryProvider.notifier).set(false);
    type(container, '2+3=');
    await pumpEventQueue();
    expect(container.read(historyProvider), isEmpty);
    expect(prefs.values[History.storageKey], isNull);
    expect(prefs.values['calculator_keep_history'], 'false');
  });

  test('a stored "off" holds from the start, before it is read', () async {
    final prefs = SlowStore()
      ..values['calculator_keep_history'] = 'false'
      ..values[History.storageKey] = History.encode([entry('9 + 9', 18)]);
    final container = testContainer(prefs: prefs);
    // A calculation finished while the settings are still being read.
    type(container, '2+3=');
    prefs.gate.complete();
    await container.read(historyProvider.notifier).loaded;
    await pumpEventQueue();
    expect(container.read(keepHistoryProvider), isFalse);
    // Nothing of it reached the device or stayed on screen, and the old
    // list was not read back in.
    expect(prefs.values[History.storageKey], '[]');
    expect(container.read(historyProvider), isEmpty);
  });

  test('a slow first read cannot bring cleared calculations back', () async {
    final prefs = SlowStore()
      ..values[History.storageKey] = History.encode([entry('9 + 9', 18)]);
    final container = testContainer(prefs: prefs);
    container.read(historyProvider);
    final cleared = container.read(historyProvider.notifier).clear();
    prefs.gate.complete();
    await cleared;
    await container.read(historyProvider.notifier).loaded;
    expect(container.read(historyProvider), isEmpty);
    expect(prefs.values[History.storageKey], '[]');
  });

  test('calculations finished during the first read stay on top', () async {
    final prefs = SlowStore()
      ..values[History.storageKey] = History.encode([entry('9 + 9', 18)]);
    final container = testContainer(prefs: prefs);
    type(container, '2+3=');
    prefs.gate.complete();
    await container.read(historyProvider.notifier).loaded;
    await pumpEventQueue();
    expect(
      [for (final e in container.read(historyProvider)) e.expression],
      ['2 + 3', '9 + 9'],
    );
    expect(
      [
        for (final e in History.decode(prefs.values[History.storageKey]!))
          e.expression,
      ],
      ['2 + 3', '9 + 9'],
    );
  });

  test('a broken store never stops a calculation', () async {
    final container = testContainer(prefs: BrokenStore());
    type(container, '2+3=');
    await pumpEventQueue();
    expect(container.read(historyProvider).single.result, '5');
    await container.read(historyProvider.notifier).clear();
    await container.read(keepHistoryProvider.notifier).set(false);
    await container.read(angleProvider.notifier).toggle();
    expect(container.read(angleProvider), AngleUnit.radians);
  });

  test('what is stored is read with care', () {
    expect(History.decode('not json'), isEmpty);
    expect(History.decode('{"e":"1","v":"1"}'), isEmpty);
    expect(History.decode('[1, "x", null, {"e": 5, "v": "1"}]'), isEmpty);
    expect(History.decode('[{"e":"1 + 1","v":"1/0"}]'), isEmpty);
    expect(
      History.decode(
        '[{"e":"1 + 1","v":"2"},{"e":"bad"},{"e":"√(2)","v":"~1.5"}]',
      ),
      [
        entry('1 + 1', 2),
        const HistoryEntry(
          expression: '√(2)',
          value: CalcValue.approximate(1.5),
        ),
      ],
    );
    final long = jsonEncode([
      for (var i = 0; i < 500; i++) {'e': '$i', 'v': '$i'},
    ]);
    expect(History.decode(long), hasLength(100));
  });

  test('the angle unit is remembered', () async {
    final prefs = InMemoryPreferencesStore();
    final first = testContainer(prefs: prefs);
    expect(first.read(angleProvider), AngleUnit.degrees);
    await first.read(angleProvider.notifier).toggle();
    expect(prefs.values['calculator_angle'], 'radians');

    final second = testContainer(prefs: prefs);
    second.read(angleProvider);
    expect(
      await second.read(angleProvider.notifier).settled(),
      AngleUnit.radians,
    );

    // Something else in the store keeps the default.
    prefs.values['calculator_angle'] = 'gradians';
    final third = testContainer(prefs: prefs);
    third.read(angleProvider);
    expect(
      await third.read(angleProvider.notifier).settled(),
      AngleUnit.degrees,
    );
  });
}
