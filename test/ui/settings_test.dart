import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_calculator/app/history.dart';
import 'package:zerotrust_calculator/app_info.dart';
import 'package:zerotrust_calculator/ui/settings_page.dart';

import '../support/app.dart';

void main() {
  testWidgets('settings: no account, Calculator\'s rows, in order', (
    tester,
  ) async {
    window(tester, const Size(412, 3000));
    await tester.pumpWidget(testApp(home: const CalculatorSettingsPage()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Calculator has no account: nothing offers one.
    expect(find.text('Sign in or create an account'), findsNothing);
    expect(find.text('Account'), findsNothing);
    expect(find.text('Sign out'), findsNothing);
    // And it cannot reach the internet, so it offers no update check.
    expect(find.textContaining('update'), findsNothing);
    expect(find.textContaining('Update'), findsNothing);

    final section = tester.getRect(find.text('Zero-Trust Calculator').first);
    final keep = tester.getRect(key('settings-keep-history'));
    final clear = tester.getRect(key('settings-clear-history'));
    final internet = tester.getRect(key('settings-no-internet'));
    expect(section.bottom, lessThanOrEqualTo(keep.top));
    expect(keep.bottom, lessThanOrEqualTo(clear.top));
    expect(clear.bottom, lessThanOrEqualTo(internet.top));
    expect(
      tester.widget<SwitchListTile>(key('settings-keep-history')).value,
      isTrue,
    );
    expect(
      find.textContaining('Your last 100 calculations stay on this phone only'),
      findsOneWidget,
    );
    expect(find.text('No internet permission'), findsOneWidget);
    // Nothing kept yet, so nothing to clear.
    expect(
      tester.widget<ListTile>(key('settings-clear-history')).enabled,
      isFalse,
    );
    // The suite's own rows are there too, with the app's version.
    expect(find.text('Language'), findsOneWidget);
    expect(find.textContaining('Version $appVersion'), findsOneWidget);
  });

  testWidgets('settings in Hebrew on a small phone with large text', (
    tester,
  ) async {
    window(tester, smallPhone);
    await tester.pumpWidget(
      testApp(
        home: const CalculatorSettingsPage(),
        locale: hebrew,
        textScale: 1.3,
      ),
    );
    await tester.pumpAndSettle();
    for (final name in [
      'settings-keep-history',
      'settings-clear-history',
      'settings-no-internet',
    ]) {
      await scrollTo(tester, key(name));
      final rect = tester.getRect(key(name));
      expect(rect.left, greaterThanOrEqualTo(0), reason: name);
      expect(rect.right, lessThanOrEqualTo(smallPhone.width), reason: name);
    }
    expect(find.text('ללא הרשאת אינטרנט'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('"Keep history" off forgets what was kept and keeps no more', (
    tester,
  ) async {
    window(tester, pixel);
    final prefs = InMemoryPreferencesStore();
    await tester.pumpWidget(testApp(prefs: prefs));
    await tester.pumpAndSettle();
    await press(tester, ['2', 'add', '3', 'equals']);
    await tester.pumpAndSettle();
    expect(History.decode(prefs.values[History.storageKey]!), hasLength(1));

    await tester.tap(key('home-settings'));
    await tester.pumpAndSettle();
    await scrollTo(tester, key('settings-keep-history'));
    await tester.tap(key('settings-keep-history'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SwitchListTile>(key('settings-keep-history')).value,
      isFalse,
    );
    expect(prefs.values['calculator_keep_history'], 'false');
    expect(prefs.values[History.storageKey], '[]');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await press(tester, ['clear', '6', 'multiply', '7', 'equals']);
    await tester.pumpAndSettle();
    expect(textOf(tester, 'display-main'), '42');
    expect(prefs.values[History.storageKey], '[]');
    await tester.tap(key('home-history'));
    await tester.pumpAndSettle();
    expect(
      textOf(tester, 'history-empty'),
      'History is switched off. You can switch it on in Settings.',
    );
  });

  testWidgets('"Clear history" in settings asks first', (tester) async {
    window(tester, pixel);
    final prefs = InMemoryPreferencesStore();
    await tester.pumpWidget(testApp(prefs: prefs));
    await tester.pumpAndSettle();
    await press(tester, ['2', 'add', '3', 'equals']);
    await tester.tap(key('home-settings'));
    await tester.pumpAndSettle();
    await scrollTo(tester, key('settings-clear-history'));
    expect(
      tester.widget<ListTile>(key('settings-clear-history')).enabled,
      isTrue,
    );
    await tester.tap(key('settings-clear-history'));
    await tester.pumpAndSettle();
    expect(
      find.text('Every calculation kept on this phone will be removed.'),
      findsOneWidget,
    );
    await tester.tap(key('clear-history-confirm'));
    await tester.pumpAndSettle();
    expect(find.text('History cleared'), findsOneWidget);
    expect(prefs.values[History.storageKey], '[]');
    expect(
      tester.widget<ListTile>(key('settings-clear-history')).enabled,
      isFalse,
    );
    // The switch itself is untouched.
    expect(prefs.values.containsKey('calculator_keep_history'), isFalse);
  });
}
