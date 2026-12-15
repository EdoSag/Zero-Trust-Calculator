import 'package:flutter/material.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

/// Calculator's accent in the suite (rose). The brand seed (indigo) is
/// shared by every app.
const Color calculatorAccent = Color(0xFFF43F5E);

/// Calculator in the suite. Not in the core's `ZtSuite` list yet, so the
/// other apps don't link to it before it is released.
const ZtSuiteApp calculatorSuiteApp = ZtSuiteApp(
  appId: 'calculator',
  name: 'Calculator',
  tagline: 'Exact sums that never leave your phone',
  icon: Icons.calculate_outlined,
  accent: calculatorAccent,
  androidPackage: 'dev.sagron.zerotrustcalculator',
  hasAccount: false,
);

const ZtAppConfig calculatorAppConfig = ZtAppConfig(
  appId: 'calculator',
  displayName: 'Zero-Trust Calculator',
  accent: calculatorAccent,
  // Nothing to lock: there is no account and no vault.
  autoLockAfter: null,
);

/// Calculator has no account: every sum is worked out on the device, and
/// the app cannot reach the internet at all. The shared settings screen
/// then shows only what needs no account (language, theme, the app's own
/// rows, About), as in ZT Doctor.
class NoAccountBackend implements AccountBackend {
  const NoAccountBackend();

  @override
  String? get currentUserId => null;

  @override
  String? get currentEmail => null;

  @override
  Future<void> signOut() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('ZT Calculator has no account');
}
