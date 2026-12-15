import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../engine/format.dart';
import '../engine/value.dart';
import 'settings.dart';

/// One finished sum.
class HistoryEntry {
  const HistoryEntry({required this.expression, required this.value});

  /// The sum as it was shown: `2 × (3 + 4)`.
  final String expression;

  /// The answer, whole, so that using it again loses no digits.
  final CalcValue value;

  String get result => formatValue(value);

  Map<String, Object?> toJson() => {'e': expression, 'v': value.encode()};

  static HistoryEntry? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final expression = json['e'];
    final encoded = json['v'];
    if (expression is! String || encoded is! String) return null;
    if (expression.length > 2000) return null;
    final value = CalcValue.tryDecode(encoded);
    if (value == null) return null;
    return HistoryEntry(expression: expression, value: value);
  }

  @override
  bool operator ==(Object other) =>
      other is HistoryEntry &&
      other.expression == expression &&
      other.value == value;

  @override
  int get hashCode => Object.hash(expression, value);
}

/// The finished sums, newest first. Kept on this device only, in the
/// suite's settings store (the Android Keystore encrypts it), and only
/// while "Keep history" is on.
class History extends Notifier<List<HistoryEntry>> {
  static const storageKey = 'calculator_history';

  /// Older sums fall off the end.
  static const maxEntries = 100;

  late Future<void> _loaded;

  /// Set once the list was changed here, so a slow first read cannot
  /// bring cleared sums back.
  bool _cleared = false;

  @override
  List<HistoryEntry> build() {
    _cleared = false;
    _loaded = _load();
    return const [];
  }

  /// Done once the stored list is read (or could not be).
  Future<void> get loaded => _loaded;

  Future<void> _load() async {
    final String? stored;
    try {
      final keep = await ref.read(keepHistoryProvider.notifier).settled();
      if (!keep) return;
      stored = await ref.read(ztPreferencesStoreProvider).read(storageKey);
    } on Object {
      return; // Unreadable: start empty.
    }
    if (stored == null || _cleared || !ref.mounted) return;
    final entries = decode(stored);
    // Sums finished while the list was being read come first.
    state = [...state, ...entries].take(maxEntries).toList(growable: false);
  }

  /// Reads what [encode] wrote. Anything that is not a list of sums gives
  /// an empty list, and a line that is not a sum is skipped.
  static List<HistoryEntry> decode(String stored) {
    final Object? json;
    try {
      json = jsonDecode(stored);
    } on FormatException {
      return const [];
    }
    if (json is! List) return const [];
    return [
      for (final item in json.take(maxEntries))
        if (HistoryEntry.tryFromJson(item) case final entry?) entry,
    ];
  }

  static String encode(List<HistoryEntry> entries) =>
      jsonEncode([for (final entry in entries) entry.toJson()]);

  Future<void> add(HistoryEntry entry) async {
    if (!ref.read(keepHistoryProvider)) return;
    state = [entry, ...state].take(maxEntries).toList(growable: false);
    await _save();
  }

  /// Forgets every sum, on screen and on the device.
  Future<void> clear() async {
    _cleared = true;
    state = const [];
    await _save();
  }

  Future<void> _save() async {
    try {
      // First let the stored list be read: writing before that would
      // replace it with the one calculation just finished.
      try {
        await _loaded.timeout(const Duration(seconds: 10));
      } on TimeoutException {
        // A store that does not answer: try the write all the same.
      }
      // A stored "off" that was still being read wins: nothing is kept
      // against it.
      final keep = await ref.read(keepHistoryProvider.notifier).settled();
      if (!ref.mounted) return;
      if (!keep) state = const [];
      await ref
          .read(ztPreferencesStoreProvider)
          .write(storageKey, encode(state));
    } on Object {
      // The list still holds until the app closes.
    }
  }
}

final historyProvider = NotifierProvider<History, List<HistoryEntry>>(
  History.new,
);
