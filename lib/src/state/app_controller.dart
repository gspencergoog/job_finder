/// Single-writer application state controller constructed via explicit DI.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/models.dart';
import '../domain/preference_decoder.dart';
import '../domain/seed_catalog.dart';
import '../domain/snapshot_codec.dart';
import '../storage/local_state_store.dart';
import '../storage/url_fragment_adapter.dart';

/// Active top-level interaction mode tracked separately from [StorageHealth].
enum AppViewMode { interactive, snapshotViewer, bundleImportPrompt }

class _UndoVerdictEntry {
  const _UndoVerdictEntry({
    required this.roleId,
    required this.previousReaction,
    required this.previousDeckIndex,
  });

  final String roleId;
  final RoleReaction previousReaction;
  final int previousDeckIndex;
}

/// Owns all mutations to [UserState], storage health, snapshot viewing,
/// custom role bundles, and preference decoding.
class AppController extends ChangeNotifier {
  AppController({
    required this._store,
    required this._urlFragmentAdapter,
    this._codec = const DefaultSnapshotCodec(),
    this._decoder = const PreferenceDecoder(),
    this._catalog = const SeedCatalog(),
  });

  LocalStateStore _store;
  final UrlFragmentAdapter _urlFragmentAdapter;
  final SnapshotCodec _codec;
  final PreferenceDecoder _decoder;
  final SeedCatalog _catalog;

  StreamSubscription<String>? _fragmentSub;
  UserState _localState = UserState.empty();
  UserState? _viewedSnapshot;
  RoleBundle? _pendingBundle;
  StorageHealth _storageHealth = StorageHealth.normal;
  AppViewMode _viewMode = AppViewMode.interactive;
  String? _rawCorruptOrFutureJson;
  int? _unsupportedFoundVersion;
  String? _statusNotice;
  int _currentDeckIndex = 0;
  bool _tapHintDismissed = false;
  bool _initialized = false;
  _UndoVerdictEntry? _lastUndo;

  /// Bundled anonymous seed catalog.
  SeedCatalog get catalog => _catalog;

  /// Active codec used for `#s=`, `#b=`, and clipboard JSON export/import.
  SnapshotCodec get codec => _codec;

  /// Whether [initialize] has completed.
  bool get isInitialized => _initialized;

  /// Current storage health (orthogonal to [viewMode]).
  StorageHealth get storageHealth => _storageHealth;

  /// Current active view mode.
  AppViewMode get viewMode => _viewMode;

  /// True while inspecting a shared `#s=` or pasted JSON snapshot read-only.
  bool get isViewingSnapshot => _viewMode == AppViewMode.snapshotViewer;

  /// The state currently rendered by UI views (snapshot if viewing, else local).
  UserState get activeState => _viewedSnapshot ?? _localState;

  /// Local persisted state (untouched while inspecting a snapshot).
  UserState get localState => _localState;

  /// Pending `#b=` bundle awaiting user confirmation.
  RoleBundle? get pendingBundle => _pendingBundle;

  /// Raw stored JSON preserved in memory when corrupt or future-version occurs.
  String? get recoveryRawJson => _rawCorruptOrFutureJson;

  /// Newer schema version discovered in storage when [storageHealth] is
  /// [StorageHealth.unsupportedFutureVersion].
  int? get unsupportedFoundVersion => _unsupportedFoundVersion;

  /// Latest non-fatal notice for snackbars or inline feedback.
  String? get statusNotice => _statusNotice;

  /// Active role card index inside `TastingDeckView`.
  int get currentDeckIndex => _currentDeckIndex;

  /// Whether the first-card statement-chip tap hint was dismissed.
  bool get tapHintDismissed => _tapHintDismissed;

  /// Whether mutations to local state are currently allowed.
  bool get canEditActive => _canMutateLocal();

  /// Validates that [rawUrl] is a safe `http://` or `https://` URL without
  /// unencoded parentheses.
  static bool isValidPortalUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.contains('(') || trimmed.contains(')')) return false;
    final uri = Uri.tryParse(trimmed);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  /// Whether a previous verdict change can be undone.
  bool get canUndo => !isViewingSnapshot && _lastUndo != null;

  /// Combined seeded + custom roles visible in the active state.
  List<RoleEntry> get allRoles => List<RoleEntry>.unmodifiable(<RoleEntry>[
    ..._catalog.roles,
    ...activeState.customRoles,
  ]);

  /// Computed 5-axis profile, ranked tracks, and non-axis guardrails.
  PreferenceProfile get profile => _decoder.evaluate(allRoles, activeState);

  /// Loads persisted state, inspects any initial `#s=` or `#b=` fragment,
  /// and subscribes to in-session `hashchange` updates.
  Future<void> initialize() async {
    if (_initialized) return;
    await _loadInitialStorage();
    _handleIncomingFragment(_urlFragmentAdapter.currentFragment());
    _fragmentSub = _urlFragmentAdapter.onFragmentChanged().listen(
      _handleIncomingFragment,
    );
    _selectFirstUnratedIndex();
    _initialized = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _fragmentSub?.cancel();
    super.dispose();
  }

  /// Clears [statusNotice] after the UI displays it.
  void clearStatusNotice() {
    if (_statusNotice == null) return;
    _statusNotice = null;
    notifyListeners();
  }

  /// Dismisses the first-card chip tap hint.
  void dismissTapHint() {
    if (_tapHintDismissed) return;
    _tapHintDismissed = true;
    notifyListeners();
  }

  /// Moves the Tasting Deck to [index] clamped within [allRoles].
  void setDeckIndex(int index) {
    final roles = allRoles;
    if (roles.isEmpty) return;
    final clamped = index.clamp(0, roles.length - 1);
    if (clamped == _currentDeckIndex) return;
    _currentDeckIndex = clamped;
    notifyListeners();
  }

  /// Moves the Tasting Deck to the role matching [roleId], if present.
  void openRoleInDeck(String roleId) {
    final index = allRoles.indexWhere((r) => r.id == roleId);
    if (index >= 0) {
      setDeckIndex(index);
    }
  }

  /// Advances the Tasting Deck by one card.
  void nextCard() => setDeckIndex(_currentDeckIndex + 1);

  /// Moves the Tasting Deck back by one card.
  void previousCard() => setDeckIndex(_currentDeckIndex - 1);

  /// Returns the reaction recorded for [roleId] in [activeState].
  RoleReaction reactionFor(String roleId) =>
      activeState.reactions[roleId] ?? const RoleReaction();

  /// Sets [verdict] for [roleId] without auto-advancing the card.
  Future<void> setVerdict(String roleId, ReactionVerdict verdict) async {
    if (!_canMutateLocal()) return;
    final previous = reactionFor(roleId);
    _lastUndo = _UndoVerdictEntry(
      roleId: roleId,
      previousReaction: previous,
      previousDeckIndex: _currentDeckIndex,
    );
    final clearedReasons =
        verdict == ReactionVerdict.wouldTry ||
            verdict == ReactionVerdict.unrated
        ? const <RejectionReason>{}
        : previous.reasons;
    final updated = previous.copyWith(
      verdict: verdict,
      reasons: clearedReasons,
    );
    await _saveReaction(roleId, updated);
  }

  /// Reverts the most recent verdict change.
  Future<void> undoLastVerdict() async {
    final undo = _lastUndo;
    if (undo == null || !_canMutateLocal()) return;
    _lastUndo = null;
    _currentDeckIndex = undo.previousDeckIndex.clamp(
      0,
      allRoles.isEmpty ? 0 : allRoles.length - 1,
    );
    await _saveReaction(undo.roleId, undo.previousReaction);
  }

  /// Cycles a statement chip `neutral -> liked -> disliked -> neutral`.
  Future<void> cycleStatementChip(String roleId, String statementId) async {
    if (!_canMutateLocal()) return;
    final current = reactionFor(roleId);
    final nextSentiment = (current.chips[statementId] ?? ChipSentiment.neutral)
        .next();
    final chips = Map<String, ChipSentiment>.from(current.chips);
    if (nextSentiment == ChipSentiment.neutral) {
      chips.remove(statementId);
    } else {
      chips[statementId] = nextSentiment;
    }
    await _saveReaction(roleId, current.copyWith(chips: chips));
  }

  /// Toggles a [RejectionReason] tag for [roleId].
  Future<void> toggleRejectionReason(
    String roleId,
    RejectionReason reason,
  ) async {
    if (!_canMutateLocal()) return;
    final current = reactionFor(roleId);
    final reasons = Set<RejectionReason>.from(current.reasons);
    if (!reasons.remove(reason)) {
      reasons.add(reason);
    }
    await _saveReaction(roleId, current.copyWith(reasons: reasons));
  }

  /// Updates the free-text note attached to [roleId].
  Future<void> setRoleNote(String roleId, String note) async {
    if (!_canMutateLocal()) return;
    final current = reactionFor(roleId);
    if (current.note == note) return;
    await _saveReaction(roleId, current.copyWith(note: note));
  }

  /// Adds a user-created custom role with track-default axis weights.
  Future<RoleEntry?> addCustomRole({
    required String title,
    required String company,
    required String location,
    required CareerTrackId track,
    required bool isWestCoast,
    required bool isDefenseOrClearance,
    String portalUrl = '',
    String salaryRange = '',
    String workSetting = '',
    String typicalSchedule = '',
    String hiringWindow = '',
    List<String> keySkills = const <String>[],
    List<String> dutyBullets = const <String>[],
    String tradeoffBullet = '',
  }) async {
    if (!_canMutateLocal()) return null;
    final cleanTitle = title.trim();
    final cleanCompany = company.trim();
    final slug = _buildCustomSlug(cleanCompany, cleanTitle);
    final statements = <StatementItem>[];
    for (var i = 0; i < dutyBullets.length; i++) {
      final text = dutyBullets[i].trim();
      if (text.isEmpty) continue;
      statements.add(
        StatementItem(
          id: '$slug-d${i + 1}',
          category: StatementCategory.typicalTuesday,
          text: text,
          taggedAxes: const <PreferenceAxis>[
            PreferenceAxis.hardwareVsCode,
            PreferenceAxis.labVsDesk,
          ],
        ),
      );
    }
    if (tradeoffBullet.trim().isNotEmpty) {
      statements.add(
        StatementItem(
          id: '$slug-tr1',
          category: StatementCategory.honestTradeoff,
          text: tradeoffBullet.trim(),
          taggedAxes: const <PreferenceAxis>[PreferenceAxis.researchVsProcess],
        ),
      );
    }
    final portals = <RolePortal>[
      if (portalUrl.trim().isNotEmpty)
        RolePortal(label: 'Job Posting', url: portalUrl.trim()),
    ];
    final role = RoleEntry(
      id: slug,
      track: track,
      title: cleanTitle,
      company: cleanCompany,
      location: location.trim(),
      isWestCoast: isWestCoast,
      isDefenseOrClearance: isDefenseOrClearance,
      portals: portals,
      axisPositions:
          SeedCatalog.trackDefaults[track] ??
          SeedCatalog.trackDefaults[CareerTrackId.hardwareTest]!,
      statements: statements,
      salaryRange: salaryRange.trim(),
      workSetting: workSetting.trim(),
      typicalSchedule: typicalSchedule.trim(),
      hiringWindow: hiringWindow.trim(),
      keySkills: keySkills
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      isCustom: true,
    );
    final updatedRoles = <RoleEntry>[..._localState.customRoles, role];
    await _persistLocalState(_localState.copyWith(customRoles: updatedRoles));
    return role;
  }

  /// Updates a locally editable resume bullet template.
  Future<void> setResumeEdit(String templateId, String text) async {
    if (!_canMutateLocal()) return;
    final edits = Map<String, String>.from(_localState.resumeEdits);
    final template = _catalog.resumeTemplates.where((t) => t.id == templateId);
    final defaultText = template.isEmpty ? '' : template.first.defaultBullet;
    if (text.trim().isEmpty || text == defaultText) {
      edits.remove(templateId);
    } else {
      edits[templateId] = text;
    }
    await _persistLocalState(_localState.copyWith(resumeEdits: edits));
  }

  /// Returns the effective text for resume template [template].
  String resumeTextFor(ResumeTemplate template) =>
      activeState.resumeEdits[template.id] ?? template.defaultBullet;

  /// Returns whether all leaf IDs of [item] are checked off in [activeState].
  bool isActionItemCompleted(ActionPlanItem item) {
    final leaves = item.leafIds;
    return leaves.isNotEmpty &&
        leaves.every(activeState.completedActionIds.contains);
  }

  /// Returns whether [subStepId] is checked off in [activeState].
  bool isActionSubStepCompleted(String subStepId) =>
      activeState.completedActionIds.contains(subStepId);

  /// Returns the count of completed sub-steps for [item] in [activeState].
  int completedSubStepCount(ActionPlanItem item) => item.subSteps
      .where((step) => activeState.completedActionIds.contains(step.id))
      .length;

  /// Count of top-level Action Plan items completed in [activeState].
  int get completedActionCount =>
      _catalog.actionPlanItems.where(isActionItemCompleted).length;

  /// Returns the stored private note for [itemId] in [activeState].
  String actionNoteFor(String itemId) => activeState.actionNotes[itemId] ?? '';

  /// Toggles all leaf IDs of [itemId] on or off.
  ///
  /// Incomplete items (unchecked or partial) transition to fully checked;
  /// fully checked items transition to unchecked.
  Future<void> toggleActionItem(String itemId) async {
    if (!_canMutateLocal()) return;
    final item = _findActionItem(itemId);
    if (item == null) return;
    final nextIds = Set<String>.from(_localState.completedActionIds);
    if (isActionItemCompleted(item)) {
      nextIds.removeAll(item.leafIds);
    } else {
      nextIds.addAll(item.leafIds);
    }
    await _persistLocalState(_localState.copyWith(completedActionIds: nextIds));
  }

  /// Toggles a single sub-step leaf ID inside [itemId].
  Future<void> toggleActionSubStep(String itemId, String subStepId) async {
    if (!_canMutateLocal()) return;
    final item = _findActionItem(itemId);
    if (item == null) return;
    final belongs = item.subSteps.any((step) => step.id == subStepId);
    if (!belongs) return;
    final nextIds = Set<String>.from(_localState.completedActionIds);
    if (!nextIds.remove(subStepId)) {
      nextIds.add(subStepId);
    }
    await _persistLocalState(_localState.copyWith(completedActionIds: nextIds));
  }

  /// Updates the local private note attached to Action Plan [itemId].
  Future<void> setActionNote(String itemId, String note) async {
    if (!_canMutateLocal()) return;
    if (_findActionItem(itemId) == null) return;
    final clamped = clampActionNote(note);
    final normalized = clamped.trim().isEmpty ? '' : clamped;
    final existing = _localState.actionNotes[itemId] ?? '';
    if (existing == normalized) return;
    final nextNotes = Map<String, String>.from(_localState.actionNotes);
    if (normalized.isEmpty) {
      nextNotes.remove(itemId);
    } else {
      nextNotes[itemId] = normalized;
    }
    await _persistLocalState(_localState.copyWith(actionNotes: nextNotes));
  }

  ActionPlanItem? _findActionItem(String itemId) {
    for (final item in _catalog.actionPlanItems) {
      if (item.id == itemId) return item;
    }
    return null;
  }

  /// Encodes the active state into a `#s=` URL fragment or JSON overflow.
  EncodeResult encodeCurrentSnapshot({bool includeResumeEdits = false}) =>
      _codec.encodeSnapshot(
        activeState,
        includeResumeEdits: includeResumeEdits,
      );

  /// Encodes all custom roles into a shareable `#b=` bundle.
  EncodeResult encodeCustomRoleBundle({
    String bundleTitle = 'Shared Physics Roles',
  }) {
    final bundle = RoleBundle(
      bundleTitle: bundleTitle,
      roles: activeState.customRoles,
    );
    return _codec.encodeBundle(bundle);
  }

  /// Encodes the active state as canonical JSON for clipboard email sharing.
  String encodeCurrentJson({bool includeResumeEdits = false}) =>
      _codec.encodeJson(
        activeState,
        includeResumeEdits: includeResumeEdits,
        pretty: true,
      );

  /// Parses pasted JSON text from an email and opens non-destructive
  /// [AppViewMode.snapshotViewer] on success.
  DecodeResult<UserState> inspectPastedJson(String rawText) {
    final decoded = _codec.decodeJson(rawText);
    if (decoded is DecodeOk<UserState>) {
      _viewedSnapshot = decoded.value;
      _viewMode = AppViewMode.snapshotViewer;
      _currentDeckIndex = 0;
      notifyListeners();
    }
    return decoded;
  }

  /// Exits [AppViewMode.snapshotViewer] without altering local state.
  void dismissSnapshotViewer() {
    if (_viewMode != AppViewMode.snapshotViewer) return;
    _viewedSnapshot = null;
    _viewMode = AppViewMode.interactive;
    _urlFragmentAdapter.clearFragment();
    _selectFirstUnratedIndex();
    notifyListeners();
  }

  /// Imports the currently viewed snapshot into local storage after user confirmation.
  Future<void> importViewedSnapshotIntoLocal() async {
    final snapshot = _viewedSnapshot;
    if (snapshot == null) return;
    if (_storageHealth == StorageHealth.unsupportedFutureVersion) return;
    _viewedSnapshot = null;
    _viewMode = AppViewMode.interactive;
    _urlFragmentAdapter.clearFragment();
    final mergedEdits = snapshot.resumeEdits.isEmpty
        ? _localState.resumeEdits
        : snapshot.resumeEdits;
    final mergedActions = snapshot.completedActionIds.isEmpty
        ? _localState.completedActionIds
        : snapshot.completedActionIds;
    final mergedActionNotes = snapshot.actionNotes.isEmpty
        ? _localState.actionNotes
        : snapshot.actionNotes;
    await _persistLocalState(
      snapshot.copyWith(
        resumeEdits: mergedEdits,
        completedActionIds: mergedActions,
        actionNotes: mergedActionNotes,
      ),
    );
    _selectFirstUnratedIndex();
    notifyListeners();
  }

  /// Merges [pendingBundle] roles into `localState.customRoles`, deduplicating
  /// by `role.id` or normalized `(company, title, firstPortalUrlOrEmpty)`.
  Future<int> confirmBundleImport() async {
    final bundle = _pendingBundle;
    if (bundle == null) return 0;
    _pendingBundle = null;
    _viewMode = AppViewMode.interactive;
    _urlFragmentAdapter.clearFragment();

    final existingRoles = <RoleEntry>[
      ..._catalog.roles,
      ..._localState.customRoles,
    ];
    final existingIds = existingRoles.map((r) => r.id).toSet();
    final existingKeys = existingRoles.map(_dedupKey).toSet();

    final added = <RoleEntry>[];
    for (final role in bundle.roles) {
      final key = _dedupKey(role);
      if (existingIds.contains(role.id) || existingKeys.contains(key)) {
        continue;
      }
      existingIds.add(role.id);
      existingKeys.add(key);
      added.add(role);
    }

    if (added.isNotEmpty && _canMutateLocal()) {
      await _persistLocalState(
        _localState.copyWith(
          customRoles: <RoleEntry>[..._localState.customRoles, ...added],
        ),
      );
    } else {
      notifyListeners();
    }
    return added.length;
  }

  /// Cancels a pending `#b=` bundle import prompt.
  void cancelBundleImport() {
    if (_viewMode != AppViewMode.bundleImportPrompt) return;
    _pendingBundle = null;
    _viewMode = AppViewMode.interactive;
    _urlFragmentAdapter.clearFragment();
    notifyListeners();
  }

  /// Resets corrupted storage to a fresh v1 state after the user chooses
  /// `"Reset Fresh"`.
  Future<void> resetCorruptStorageFresh() async {
    await _store.clearState();
    _localState = UserState.empty();
    _rawCorruptOrFutureJson = null;
    _unsupportedFoundVersion = null;
    _storageHealth = StorageHealth.normal;
    _viewMode = AppViewMode.interactive;
    _currentDeckIndex = 0;
    await _persistLocalState(_localState);
  }

  /// Builds a concise, human-readable Markdown summary of the active state.
  String buildMarkdownSummary() {
    final currentProfile = profile;
    final buffer = StringBuffer()
      ..writeln('# Physics Job Explorer Summary')
      ..writeln()
      ..writeln(
        'Rated ${currentProfile.ratedCount} of ${currentProfile.totalCount} roles.',
      )
      ..writeln();

    buffer.writeln('## Top Tracks');
    for (final ranking in currentProfile.trackRankings.take(3)) {
      if (ranking.ratedCount == 0) continue;
      buffer.writeln(
        '- ${ranking.track.displayName}: ${ranking.wouldTryCount} Would try, '
        '${ranking.maybeCount} Maybe, ${ranking.hardNoCount} Hard no',
      );
    }

    if (currentProfile.guardrails.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('## Guardrails & Dealbreakers');
      for (final entry in currentProfile.guardrails.entries) {
        buffer.writeln('- ${entry.key.label}: ${entry.value.join(', ')}');
      }
    }

    final wouldTryRoles = allRoles
        .where((r) => reactionFor(r.id).verdict == ReactionVerdict.wouldTry)
        .toList();
    if (wouldTryRoles.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('## Would Try Roles');
      for (final role in wouldTryRoles) {
        final paySuffix = role.salaryRange.isEmpty
            ? ''
            : ' [${role.salaryRange}]';
        buffer.writeln(
          '- ${role.title} (${role.company}) - ${role.location}$paySuffix',
        );
      }
    }

    _appendActionPlanProgress(buffer);
    return buffer.toString().trimRight();
  }

  void _appendActionPlanProgress(StringBuffer buffer) {
    final completed = completedActionCount;
    if (completed == 0) return;
    final total = _catalog.actionPlanItems.length;
    buffer
      ..writeln()
      ..writeln('## Action Plan Progress')
      ..writeln('Completed $completed of $total items.');
    for (final item in _catalog.actionPlanItems) {
      if (isActionItemCompleted(item)) {
        buffer.writeln('- ${item.title}');
      }
    }
  }

  Future<void> _loadInitialStorage() async {
    final result = await _store.load();
    switch (result) {
      case LoadOk(:final state):
        _localState = state;
        _storageHealth = StorageHealth.normal;
      case LoadEmpty():
        _localState = UserState.empty();
        _storageHealth = StorageHealth.normal;
      case LoadCorrupt(:final rawJson):
        _localState = UserState.empty();
        _rawCorruptOrFutureJson = rawJson;
        await _store.saveCorruptBackupIfEmpty(rawJson);
        _storageHealth = StorageHealth.corruptBackupReady;
      case LoadUnsupportedVersion(:final foundVersion, :final rawJson):
        _localState = UserState.empty();
        _rawCorruptOrFutureJson = rawJson;
        _unsupportedFoundVersion = foundVersion;
        _storageHealth = StorageHealth.unsupportedFutureVersion;
      case LoadUnavailable():
        _localState = UserState.empty();
        _store = InMemoryStateStore(initialState: _localState);
        _storageHealth = StorageHealth.memoryFallback;
    }
  }

  void _handleIncomingFragment(String rawFragment) {
    final trimmed = rawFragment.trim();
    if (trimmed.isEmpty || trimmed == '#') return;

    if (trimmed.startsWith(DefaultSnapshotCodec.snapshotPrefix)) {
      final decoded = _codec.decodeSnapshot(trimmed);
      switch (decoded) {
        case DecodeOk<UserState>(:final value):
          _viewedSnapshot = value;
          _viewMode = AppViewMode.snapshotViewer;
          _currentDeckIndex = 0;
        case DecodeErr<UserState>(:final message):
          _statusNotice = message;
          _urlFragmentAdapter.clearFragment();
      }
      notifyListeners();
      return;
    }

    if (trimmed.startsWith(DefaultSnapshotCodec.bundlePrefix)) {
      final decoded = _codec.decodeBundle(trimmed);
      switch (decoded) {
        case DecodeOk<RoleBundle>(:final value):
          _pendingBundle = value;
          _viewMode = AppViewMode.bundleImportPrompt;
        case DecodeErr<RoleBundle>(:final message):
          _statusNotice = message;
          _urlFragmentAdapter.clearFragment();
      }
      notifyListeners();
    }
  }

  bool _canMutateLocal() =>
      !isViewingSnapshot &&
      _storageHealth != StorageHealth.unsupportedFutureVersion;

  Future<void> _saveReaction(String roleId, RoleReaction reaction) async {
    final reactions = Map<String, RoleReaction>.from(_localState.reactions);
    if (reaction.isEmpty) {
      reactions.remove(roleId);
    } else {
      reactions[roleId] = reaction;
    }
    await _persistLocalState(_localState.copyWith(reactions: reactions));
  }

  Future<void> _persistLocalState(UserState nextState) async {
    _localState = nextState.copyWith(updatedAtUtc: DateTime.now().toUtc());
    final saveResult = await _store.save(_localState);
    if (saveResult is SaveQuotaExceeded || saveResult is SaveUnavailable) {
      _store = InMemoryStateStore(initialState: _localState);
      _storageHealth = StorageHealth.memoryFallback;
    }
    notifyListeners();
  }

  void _selectFirstUnratedIndex() {
    final roles = allRoles;
    if (roles.isEmpty) {
      _currentDeckIndex = 0;
      return;
    }
    final unratedIdx = roles.indexWhere(
      (r) => reactionFor(r.id).verdict == ReactionVerdict.unrated,
    );
    _currentDeckIndex = unratedIdx >= 0 ? unratedIdx : 0;
  }

  String _dedupKey(RoleEntry role) =>
      '${role.company.trim().toLowerCase()}|'
      '${role.title.trim().toLowerCase()}|'
      '${role.firstPortalUrlOrEmpty}';

  String _buildCustomSlug(String company, String title) {
    final base = '$company-$title'
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    final prefix = base.isEmpty ? 'custom-role' : base;
    final trimmed = prefix.length > 40 ? prefix.substring(0, 40) : prefix;
    var candidate = 'custom-$trimmed';
    var suffix = 2;
    final existing = allRoles.map((r) => r.id).toSet();
    while (existing.contains(candidate)) {
      candidate = 'custom-$trimmed-$suffix';
      suffix++;
    }
    return candidate;
  }
}
