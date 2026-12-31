import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_calculator/app_info.dart';

void main() {
  test('the version shown in the app is the one in pubspec.yaml', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains(RegExp('^version: $appVersion\\+', multiLine: true)),
    );
  });

  test('the app never carries cryptography_flutter', () {
    // It breaks the shared core's key derivation in the other apps, and
    // the rule is the same for every Zero-Trust app.
    expect(
      File('pubspec.lock').readAsStringSync(),
      isNot(contains('cryptography_flutter')),
    );
  });

  /// The permissions a manifest asks for and the ones it takes out of
  /// what the libraries bring.
  ({Set<String> asked, Set<String> removed}) permissions(String path) {
    final lines = RegExp(
      r'<uses-permission[^>]*android:name="([^"]+)"[^>]*>',
    ).allMatches(File(path).readAsStringSync());
    bool takesOut(RegExpMatch m) => m.group(0)!.contains('tools:node="remove"');
    return (
      asked: {
        for (final m in lines)
          if (!takesOut(m)) m.group(1)!,
      },
      removed: {
        for (final m in lines)
          if (takesOut(m)) m.group(1)!,
      },
    );
  }

  test('the app asks Android for no permission', () {
    final main = permissions('android/app/src/main/AndroidManifest.xml');
    expect(main.asked, isEmpty);
    expect(main.removed, contains('android.permission.ACCESS_NETWORK_STATE'));
  });

  test('the build people install cannot reach the internet', () {
    final release = permissions('android/app/src/release/AndroidManifest.xml');
    expect(release.asked, isEmpty);
    expect(release.removed, contains('android.permission.INTERNET'));
  });

  test('only Flutter\'s own tools get the internet, in debug builds', () {
    for (final kind in ['debug', 'profile']) {
      final manifest = permissions('android/app/src/$kind/AndroidManifest.xml');
      expect(
        manifest.asked.difference({'android.permission.INTERNET'}),
        isEmpty,
        reason: kind,
      );
    }
  });
}
