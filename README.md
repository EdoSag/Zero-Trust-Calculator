# Zero-Trust Calculator

A calculator that cannot reach the internet, part of the
[Zero-Trust apps](https://zerotrust.bz). On the phone it is called
**ZT Calculator**; in stores and on release pages, **Zero-Trust Calculator**.

It runs on **Android 9 and later**. English and Hebrew.

## What it does

- **Everyday sums:** `+ − × ÷`, brackets, percent, and the answer so far
  under the calculation while you type.
- **More functions**, one tap away (always in sight on a tablet or a phone
  on its side): `√`, `x²`, `^`, `!`, `sin`, `cos`, `tan`, `ln`, `log`, `π`
  and `e`, in degrees or radians.
- **Exact where it can be.** Whole numbers, decimals and fractions are kept
  exact, so `0.1 + 0.2` is `0.3` and `1 ÷ 3 × 3` is `1`. Roots, logarithms
  and angles that have no exact answer are worked out to about 15 digits
  and shown to 12.
- **Percent as on a pocket calculator:** `200 + 10%` is `220`, `200 × 10%`
  is `20`.
- **History:** the last 100 calculations. A tap puts an answer back into
  the calculation. It can be cleared, or switched off in Settings.
- **Copy:** the copy button, or a long press on the answer.
- **A keyboard**, where there is one: digits and signs type, Enter is `=`,
  Backspace takes one key back, Escape clears.

Not in this version: inverse and hyperbolic functions, memory keys, unit
and currency conversion, and a home screen widget.

## Privacy

Zero-Trust Calculator asks Android for **no permission**, and the build
people install has no internet permission at all. So nothing you type can
leave the phone, and nothing can be fetched: no ads, no analytics, no crash
reports, no account.

Because it cannot reach the internet, the app does not look for its own
updates either. A new version comes from wherever you installed it.

The history is kept on the phone, in the app's private storage, encrypted
with a key held in the Android Keystore. It is left out of Android's
backups. "Keep history" in Settings switches it off and forgets what was
kept.

The links in Settings (privacy policy, terms, support) open in your
browser. The browser makes that request, not this app.

Every build checks the finished APK: the build fails if the APK asks for
the internet or any other permission, or if a library brings tracker code
in.

## How it is built

Flutter, on the shared
[Zero-Trust core](https://github.com/EdoSag/Zero-Trust-Core) for the look,
the languages and the settings screen. Calculator uses the core's
no-account mode: nothing in the app offers an account.

| Path | What is there |
|---|---|
| `lib/engine/` | The arithmetic, in plain Dart with no Flutter: exact fractions (`rational.dart`), values and functions (`value.dart`), the keys of a calculation (`tokens.dart`), working it out (`evaluator.dart`) and writing numbers (`format.dart`). |
| `lib/app/` | What the keys do (`calculator.dart`), the history, the two settings, and the app on the shared core. |
| `lib/ui/` | The screens: display, keys, history, settings. |
| `lib/l10n/` | The app's own words, English and Hebrew. |
| `test/` | Tests for the arithmetic, the keys, the history and the screens (small phone, large text, Hebrew, phone on its side, tablet). |

## Build from source

Flutter 3.47.9.

```
flutter pub get
flutter analyze
flutter test test/
flutter build apk --release --target-platform android-arm64
```

Every pull request runs the analyzer and the tests, builds the APK and
attaches it to its checks page, signed with a throwaway key. A push to
`main` publishes the signed APK as a GitHub release. Signing needs the
repository secrets named at the top of
`.github/workflows/android-apk.yml`.

## Branches and releases

Work happens on the `Dev` branch: a fix or feature branch goes into `Dev`
by pull request, and a release is a pull request from `Dev` into `main`.

The launcher icons are drawn from the suite's brand mark with
`flutter test tool/launcher_icon_test.dart`.

## License

Copyright (C) 2026 Edo Sagron (https://zerotrust.bz)

Zero-Trust is open source under the [GNU Affero General Public License v3.0](LICENSE)
(AGPL-3.0-only), the same licence Signal uses.

- You may use, study, change and share the code, including in your own projects.
- If you share a changed version, or run it for other people over a network, you must
  publish your full source code under the same licence.
- This program comes with no warranty; see the licence for details.

Third-party libraries keep their own licences; the app lists them under
Settings > Open-source licences.

### Name and logo

The AGPL covers the code, not the brand. "Zero-Trust", "ZT", the app names and icons are
reserved. If you publish a fork, give it a different name and icon so nobody mistakes it
for an official Zero-Trust app.

### Contributing

Pull requests are welcome. By sending one you agree that your contribution is licensed
under the AGPL-3.0 and that the copyright holder may also license it under other terms,
including commercially. This keeps the project able to offer paid plans and other licences.
