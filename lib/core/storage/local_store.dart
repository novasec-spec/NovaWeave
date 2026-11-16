import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Failure-tolerant key/value store for per-device persistence.
///
/// Every read and write is guarded: if the platform storage is unavailable
/// (private browsing, locked-down devices, unit tests) the data lives in
/// memory for the current session instead of crashing the app.
class LocalStore {
  LocalStore._(this._prefs);

  /// A store that never touches platform storage. Used in tests.
  factory LocalStore.inMemory() => LocalStore._(null);

  final SharedPreferences? _prefs;
  final Map<String, String> _memory = {};

  static Future<LocalStore> open() async {
    try {
      return LocalStore._(await SharedPreferences.getInstance());
    } catch (_) {
      return LocalStore._(null);
    }
  }

  String? readString(String key) {
    try {
      return _prefs?.getString(key) ?? _memory[key];
    } catch (_) {
      return _memory[key];
    }
  }

  /// Decodes a JSON value stored under [key]. Returns null if missing or corrupt.
  dynamic readJson(String key) {
    final raw = readString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeString(String key, String value) async {
    _memory[key] = value;
    try {
      await _prefs?.setString(key, value);
    } catch (_) {
      // Keep the in-memory copy only.
    }
  }

  Future<void> writeJson(String key, Object value) =>
      writeString(key, jsonEncode(value));

  Future<void> remove(String key) async {
    _memory.remove(key);
    try {
      await _prefs?.remove(key);
    } catch (_) {
      // Ignore: memory copy is already cleared.
    }
  }
}
