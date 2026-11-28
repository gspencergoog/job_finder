/// Pure-Dart storage interface and in-memory fake for local state persistence.
library;

import '../domain/models.dart';

/// Result of attempting to load persisted state on application boot.
sealed class StateLoadResult {
  const StateLoadResult();
}

/// Valid schema v1 state loaded cleanly.
final class LoadOk extends StateLoadResult {
  const LoadOk(this.state);

  final UserState state;
}

/// No previously persisted state exists yet.
final class LoadEmpty extends StateLoadResult {
  const LoadEmpty();
}

/// Persisted payload was syntactically corrupt or unreadable.
final class LoadCorrupt extends StateLoadResult {
  const LoadCorrupt({required this.rawJson, this.backupSaved = false});

  final String rawJson;
  final bool backupSaved;
}

/// Persisted payload uses a newer `schemaVersion` than this build supports.
final class LoadUnsupportedVersion extends StateLoadResult {
  const LoadUnsupportedVersion({
    required this.foundVersion,
    required this.rawJson,
  });

  final int foundVersion;
  final String rawJson;
}

/// Browser storage threw a security or availability error.
final class LoadUnavailable extends StateLoadResult {
  const LoadUnavailable(this.reason);

  final String reason;
}

/// Result of attempting to persist updated state.
sealed class StateSaveResult {
  const StateSaveResult();
}

/// State persisted cleanly.
final class SaveOk extends StateSaveResult {
  const SaveOk();
}

/// Browser storage quota was exceeded.
final class SaveQuotaExceeded extends StateSaveResult {
  const SaveQuotaExceeded();
}

/// Browser storage threw a security or availability error.
final class SaveUnavailable extends StateSaveResult {
  const SaveUnavailable(this.reason);

  final String reason;
}

/// Storage boundary for durable local state (zero UI dependencies).
abstract interface class LocalStateStore {
  Future<StateLoadResult> load();
  Future<StateSaveResult> save(UserState state);
  Future<bool> saveCorruptBackupIfEmpty(String rawJson);
  Future<void> clearState();
}

/// Pure-Dart in-memory [LocalStateStore] for unit/widget tests and runtime
/// fallback when browser storage is unavailable.
class InMemoryStateStore implements LocalStateStore {
  InMemoryStateStore({
    UserState? initialState,
    this.loadOverride,
    this.saveOverride,
    this.allowBackupWrite = true,
  }) : _state = initialState;

  UserState? _state;
  String? corruptBackup;
  int saveCount = 0;

  /// Optional scripted result returned by [load] for failure-mode testing.
  StateLoadResult? loadOverride;

  /// Optional scripted result returned by [save] for failure-mode testing.
  StateSaveResult? saveOverride;

  /// Controls whether [saveCorruptBackupIfEmpty] succeeds in failure tests.
  bool allowBackupWrite;

  /// Current state held in memory, if any.
  UserState? get currentState => _state;

  @override
  Future<StateLoadResult> load() async {
    final override = loadOverride;
    if (override != null) return override;
    final state = _state;
    if (state == null) return const LoadEmpty();
    return LoadOk(state);
  }

  @override
  Future<StateSaveResult> save(UserState state) async {
    saveCount++;
    final override = saveOverride;
    if (override != null) return override;
    _state = state;
    return const SaveOk();
  }

  @override
  Future<bool> saveCorruptBackupIfEmpty(String rawJson) async {
    if (!allowBackupWrite || rawJson.isEmpty) return false;
    corruptBackup ??= rawJson;
    return true;
  }

  @override
  Future<void> clearState() async {
    _state = null;
  }
}
