import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import 'app/calculator_config.dart';
import 'l10n/l10n.dart';
import 'ui/calculator_home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // English or Hebrew, as picked in Settings, from the first frame.
  await ZtLanguageController.preload();
  runApp(
    ProviderScope(
      overrides: [
        ztAppConfigProvider.overrideWithValue(calculatorAppConfig),
        // No account and no server: every calculation is worked out on
        // the device.
        accountServiceProvider.overrideWithValue(
          AccountService(const NoAccountBackend()),
        ),
        // The app has no internet permission, so it cannot look for
        // updates itself, whatever channel it was built for.
        ztUpdatesProvider.overrideWithValue(null),
      ],
      child: const ZeroTrustCalculatorApp(),
    ),
  );
}

class ZeroTrustCalculatorApp extends ConsumerWidget {
  const ZeroTrustCalculatorApp({super.key, this.home = const CalculatorHome()});

  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ZtThemeBuilder(
      builder: (context, theme, darkTheme, mode) => MaterialApp(
        // On-device task switcher label; the store name is Zero-Trust
        // Calculator.
        title: 'ZT Calculator',
        debugShowCheckedModeBanner: false,
        theme: theme,
        darkTheme: darkTheme,
        themeMode: mode,
        // English (default) or Hebrew, from Settings → Appearance → Language.
        locale: ref.watch(ztLanguageProvider),
        supportedLocales: ZtLanguages.supported,
        localizationsDelegates: const [
          AppL10n.delegate,
          ...ZtLanguages.delegates,
        ],
        home: home,
      ),
    );
  }
}
