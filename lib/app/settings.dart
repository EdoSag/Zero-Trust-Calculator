import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../engine/value.dart';

/// A choice kept on the device with the suite's settings store. It starts
/// at [fallback] and takes the stored value once that is read, unless the
/// user has chosen in the meantime.
abstract class StoredChoice<T> extends Notifier<T> {
  String get storageKey;
  T get fallback;
  String encode(T value);
  T? decode(String stored);

  bool _chosen = false;
  late Future<void> _loaded;

  @override
  T build() {
    _chosen = false;
    _loaded = _load();
    return fallback;
  }

  /// The choice once the stored one is read. A store that does not answer
  /// in time counts as not read.
  Future<T> settled() async {
    try {
      await _loaded.timeout(const Duration(seconds: 10));
    } on TimeoutException {
      // Keep what is shown.
    }
    return state;
  }

  Future<void> _load() async {
    final String? stored;
    try {
      stored = await ref.read(ztPreferencesStoreProvider).read(storageKey);
    } on Object {
      return; // Unreadable: keep the default.
    }
    if (stored == null || _chosen || !ref.mounted) return;
    final value = decode(stored);
    if (value != null) state = value;
  }

  Future<void> set(T value) async {
    _chosen = true;
    state = value;
    try {
      await ref
          .read(ztPreferencesStoreProvider)
          .write(storageKey, encode(value));
    } on Object {
      // The choice still holds until the app closes.
    }
  }
}

/// Degrees or radians for sin, cos and tan. Degrees unless changed.
class AngleChoice extends StoredChoice<AngleUnit> {
  @override
  String get storageKey => 'calculator_angle';

  @override
  AngleUnit get fallback => AngleUnit.degrees;

  @override
  String encode(AngleUnit value) => value.name;

  @override
  AngleUnit? decode(String stored) {
    for (final unit in AngleUnit.values) {
      if (unit.name == stored) return unit;
    }
    return null;
  }

  Future<void> toggle() =>
      set(state == AngleUnit.degrees ? AngleUnit.radians : AngleUnit.degrees);
}

final angleProvider = NotifierProvider<AngleChoice, AngleUnit>(AngleChoice.new);

/// "Keep history" in Settings: on unless the user switched it off.
class KeepHistory extends StoredChoice<bool> {
  @override
  String get storageKey => 'calculator_keep_history';

  @override
  bool get fallback => true;

  @override
  String encode(bool value) => '$value';

  @override
  bool? decode(String stored) => stored != 'false';
}

final keepHistoryProvider = NotifierProvider<KeepHistory, bool>(
  KeepHistory.new,
);
