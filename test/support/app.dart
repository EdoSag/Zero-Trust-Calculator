import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_calculator/app/calculator_config.dart';
import 'package:zerotrust_calculator/l10n/l10n.dart';
import 'package:zerotrust_calculator/ui/calculator_home.dart';

/// Logical sizes: a Pixel 10 Pro upright and on its side, the smallest
/// phone still in use, and a tablet.
const pixel = Size(412, 915);
const pixelSideways = Size(915, 412);
const smallPhone = Size(320, 568);
const tablet = Size(1280, 800);

const hebrew = Locale('he');

void window(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// What every test overrides: the suite's config, a settings store in
/// memory, no account and no update check.
List<Override> testOverrides({PreferencesStore? prefs}) => [
  ztAppConfigProvider.overrideWithValue(calculatorAppConfig),
  ztPreferencesStoreProvider.overrideWithValue(
    prefs ?? InMemoryPreferencesStore(),
  ),
  accountServiceProvider.overrideWithValue(
    AccountService(const NoAccountBackend()),
  ),
  ztUpdatesProvider.overrideWithValue(null),
];

/// The providers alone, for tests that press keys without a screen.
ProviderContainer testContainer({PreferencesStore? prefs}) {
  final container = ProviderContainer(overrides: testOverrides(prefs: prefs));
  addTearDown(container.dispose);
  return container;
}

/// The app's home (or [home]) inside the suite's theme and languages.
Widget testApp({
  Widget home = const CalculatorHome(),
  Locale? locale,
  double textScale = 1,
  PreferencesStore? prefs,
  Brightness brightness = Brightness.light,
}) => ProviderScope(
  overrides: testOverrides(prefs: prefs),
  child: MaterialApp(
    theme: brightness == Brightness.light
        ? ZtTheme.light(accent: calculatorAccent)
        : ZtTheme.dark(accent: calculatorAccent),
    locale: locale,
    supportedLocales: ZtLanguages.supported,
    localizationsDelegates: const [AppL10n.delegate, ...ZtLanguages.delegates],
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: home,
  ),
);

Finder key(String name) => find.byKey(Key(name));

/// Taps the keys named in [ids], one after another: `7`, `add`, `equals`.
Future<void> press(WidgetTester tester, List<String> ids) async {
  for (final id in ids) {
    await tester.tap(key('key-$id'));
    await tester.pump();
  }
}

/// The text of the widget with [name] as its key.
String textOf(WidgetTester tester, String name) =>
    tester.widget<Text>(key(name)).data!;

/// Scrolls the nearest list until [finder] is on screen.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

/// The whole of [finder] is inside the window.
void expectInsideWindow(WidgetTester tester, Finder finder) {
  final rect = tester.getRect(finder);
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  expect(rect.left, greaterThanOrEqualTo(0), reason: '$finder');
  expect(rect.right, lessThanOrEqualTo(size.width), reason: '$finder');
  expect(rect.top, greaterThanOrEqualTo(0), reason: '$finder');
  expect(rect.bottom, lessThanOrEqualTo(size.height), reason: '$finder');
}
