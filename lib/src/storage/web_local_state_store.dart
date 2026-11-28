/// Browser `window.localStorage` implementation of [LocalStateStore].
///
/// Import this file only from web entrypoints (`lib/main.dart`) so VM tests
/// never import `package:web`.
library;

import 'dart:convert';

import 'package:web/web.dart' as web;

import '../domain/models.dart';
import '../domain/seed_catalog.dart';
import 'local_state_store.dart';

/// Persists [UserState] under origin-namespaced `job_finder_v1_` keys.
class WebLocalStateStore implements LocalStateStore {
  const WebLocalStateStore();

  /// Primary persisted state key (namespaced for shared `github.io` origin).
  static const String stateKey = 'job_finder_v1_state';

  /// Backup key holding raw malformed JSON if a corrupt read ever occurs.
  static const String corruptBackupKey = 'job_finder_v1_corrupt_backup';

  @override
  Future<StateLoadResult> load() async {
    final String? raw;
    try {
      raw = web.window.localStorage.getItem(stateKey);
    } on Object catch (error) {
      return LoadUnavailable('Browser storage unavailable: $error');
    }
    if (raw == null || raw.trim().isEmpty) {
      return const LoadEmpty();
    }
    return _decodeStoredJson(raw);
  }

  @override
  Future<StateSaveResult> save(UserState state) async {
    final payload = jsonEncode(state.toJson(includeResumeEdits: true));
    try {
      web.window.localStorage.setItem(stateKey, payload);
      return const SaveOk();
    } on Object catch (error) {
      final text = error.toString().toLowerCase();
      if (text.contains('quota')) {
        return const SaveQuotaExceeded();
      }
      return SaveUnavailable('Could not write browser storage: $error');
    }
  }

  @override
  Future<bool> saveCorruptBackupIfEmpty(String rawJson) async {
    if (rawJson.isEmpty) return false;
    try {
      final existing = web.window.localStorage.getItem(corruptBackupKey);
      if (existing == null || existing.isEmpty) {
        web.window.localStorage.setItem(corruptBackupKey, rawJson);
      }
      return true;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> clearState() async {
    try {
      web.window.localStorage.removeItem(stateKey);
    } on Object {
      // Ignore storage removal errors during reset.
    }
  }

  StateLoadResult _decodeStoredJson(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return LoadCorrupt(rawJson: raw);
      }
      final map = <String, Object?>{
        for (final entry in decoded.entries)
          if (entry.key is String) entry.key as String: entry.value,
      };
      final sv = map['sv'];
      if (sv is int && sv > UserState.currentSchemaVersion) {
        return LoadUnsupportedVersion(foundVersion: sv, rawJson: raw);
      }
      if (sv is! int || sv < 1) {
        return LoadCorrupt(rawJson: raw);
      }
      final state = UserState.fromJson(
        map,
        trackDefaults: SeedCatalog.trackDefaults,
      );
      return LoadOk(state);
    } on Object {
      return LoadCorrupt(rawJson: raw);
    }
  }
}
