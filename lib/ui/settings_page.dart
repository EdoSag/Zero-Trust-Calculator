import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../app/history.dart';
import '../app/settings.dart';
import '../app_info.dart';
import '../l10n/l10n.dart';
import 'history_sheet.dart';

/// The suite's settings screen. Calculator has no account, so it shows
/// what needs none (language, theme, About) and Calculator's own rows.
class CalculatorSettingsPage extends ConsumerWidget {
  const CalculatorSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final hasHistory = ref.watch(historyProvider).isNotEmpty;
    return ZtSettingsPage(
      accountOptional: true,
      version: appVersion,
      onSignedOut: () => Navigator.of(context).popUntil((r) => r.isFirst),
      // The browser opens these pages. The app itself has no internet
      // permission.
      onOpenUrl: (url) => launchUrl(url, mode: LaunchMode.externalApplication),
      privacyPolicyUrl: Uri.parse('https://zerotrust.bz/privacy'),
      termsUrl: Uri.parse('https://zerotrust.bz/terms'),
      supportUrl: Uri.parse('https://zerotrust.bz/support'),
      appSection: [
        SwitchListTile(
          key: const Key('settings-keep-history'),
          secondary: const Icon(Icons.history),
          title: Text(l.keepHistory),
          subtitle: Text(l.keepHistoryHint(History.maxEntries)),
          value: ref.watch(keepHistoryProvider),
          onChanged: (on) async {
            await ref.read(keepHistoryProvider.notifier).set(on);
            // Off also forgets what was kept.
            if (!on) await ref.read(historyProvider.notifier).clear();
          },
        ),
        ListTile(
          key: const Key('settings-clear-history'),
          leading: const Icon(Icons.delete_outline),
          title: Text(l.clearHistory),
          enabled: hasHistory,
          onTap: () => confirmClearHistory(context, ref),
        ),
        ListTile(
          key: const Key('settings-no-internet'),
          leading: const Icon(Icons.cloud_off_outlined),
          title: Text(l.noInternet),
          subtitle: Text(l.noInternetHint),
        ),
      ],
    );
  }
}
