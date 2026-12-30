/// Core domain models and enums for the Physics Job Explorer PWA.
///
/// This library is pure Dart with no Flutter or browser dependencies.
library;

/// Maximum length of a per-item local Action Plan note.
const int kMaxActionNoteChars = 500;

/// Maximum length of a persisted Action Plan item or leaf ID.
const int kMaxActionIdChars = 64;

/// Maximum number of persisted completed Action Plan leaf IDs.
const int kMaxCompletedActionIds = 200;

/// Maximum number of persisted Action Plan note entries.
const int kMaxActionNoteEntries = 50;

/// Clamps [raw] to [kMaxActionNoteChars] characters.
String clampActionNote(String raw) => raw.length <= kMaxActionNoteChars
    ? raw
    : raw.substring(0, kMaxActionNoteChars);

/// The eight physics bachelor career tracks.
enum CareerTrackId {
  hardwareTest('Hardware Test & Lab Automation'),
  opticsPhotonics('Optics, Lasers & Photonics'),
  semiconductors('Semiconductors & Precision Measurement'),
  applicationsField('Technical Applications & Field'),
  aerospaceDefense('Aerospace, Space & Systems'),
  nationalLabs('National Labs & Research Centers'),
  energyMedical('Fusion, Clean Energy & Medical'),
  softwareData('Software, Data & Quantitative');

  const CareerTrackId(this.displayName);

  /// Human-readable display title for the career track.
  final String displayName;

  /// Parses a serialized track name, defaulting to [hardwareTest] if unknown.
  static CareerTrackId fromWire(Object? raw) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return hardwareTest;
  }
}

/// User reaction bucket for a concrete job role.
enum ReactionVerdict {
  unrated('Unrated'),
  wouldTry('Would try'),
  maybe('Maybe'),
  hardNo('Hard no');

  const ReactionVerdict(this.label);

  /// Display label shown on reaction controls.
  final String label;

  /// Parses a serialized verdict name, defaulting to [unrated] if unknown.
  static ReactionVerdict fromWire(Object? raw) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return unrated;
  }
}

/// Highlight state for an individual duty, fit, or tradeoff statement chip.
enum ChipSentiment {
  neutral('Neutral'),
  liked('Sounds good'),
  disliked('No thanks');

  const ChipSentiment(this.label);

  /// Accessibility and tooltip label for the chip state.
  final String label;

  /// Cycles `neutral -> liked -> disliked -> neutral`.
  ChipSentiment next() => switch (this) {
    ChipSentiment.neutral => ChipSentiment.liked,
    ChipSentiment.liked => ChipSentiment.disliked,
    ChipSentiment.disliked => ChipSentiment.neutral,
  };

  /// Parses a serialized sentiment name, mapping unknown values to [neutral].
  static ChipSentiment fromWire(Object? raw) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return neutral;
  }
}

/// Optional reasons explaining why a role was marked Maybe or Hard no.
enum RejectionReason {
  hoursIntensity('Hours / intensity'),
  defenseClearance('Defense / clearance'),
  labBound('On-site / lab-bound'),
  deskBound('Too desk-bound'),
  travelShift('Travel / shifts'),
  location('Location'),
  other('Other');

  const RejectionReason(this.label);

  /// Short chip label displayed in the rejection reason tray.
  final String label;

  /// Parses a serialized reason name, mapping unknown values to [other].
  static RejectionReason fromWire(Object? raw) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return other;
  }
}

/// Five practical preference spectrums decoded from role reactions.
///
/// Positions run from `0.0` ([lowPoleLabel]) to `1.0` ([highPoleLabel]).
enum PreferenceAxis {
  hardwareVsCode('Daily Medium', 'Physical Hardware & Lab', 'Software & Data'),
  researchVsProcess(
    'Problem Style',
    'Open-Ended Research',
    'Structured Engineering',
  ),
  startupVsEnterprise(
    'Organization Scale',
    'Small Shop / Startup',
    'Large Corp / National Lab',
  ),
  labVsDesk(
    'Work Environment',
    'Lab Bench / Cleanroom',
    'Hybrid Desk / Remote',
  ),
  commercialVsDefense(
    'Industry Boundary',
    'Commercial / Climate / Med',
    'Defense / Clearance',
  );

  const PreferenceAxis(this.title, this.lowPoleLabel, this.highPoleLabel);

  /// Heading for the preference spectrum.
  final String title;

  /// Label representing values near `0.0`.
  final String lowPoleLabel;

  /// Label representing values near `1.0`.
  final String highPoleLabel;

  /// Parses a serialized axis name, returning `null` if unknown.
  static PreferenceAxis? tryFromWire(Object? raw) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return null;
  }
}

/// Section grouping for statements inside a role card.
enum StatementCategory {
  typicalTuesday('Typical Tuesday'),
  whyYouFit('Why You Fit'),
  honestTradeoff('Honest Tradeoff');

  const StatementCategory(this.heading);

  /// Section title displayed above statement chips.
  final String heading;

  /// Parses a serialized category name, defaulting to [typicalTuesday].
  static StatementCategory fromWire(Object? raw) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return typicalTuesday;
  }
}

/// Persistence health tracked independently from the active view mode.
enum StorageHealth {
  normal,
  memoryFallback,
  corruptBackupReady,
  unsupportedFutureVersion,
}

/// Structured error kinds returned by snapshot and JSON decoding.
enum CodecErrorKind {
  malformedPayload,
  unsupportedSchema,
  corruptedData,
  payloadTooLarge,
}

/// Career portal or job-board query link attached to a role.
class RolePortal {
  const RolePortal({
    required this.label,
    required this.url,
    this.isSearchQuery = false,
  });

  /// Button or chip text shown for this link.
  final String label;

  /// Target `http://` or `https://` URL.
  final String url;

  /// Whether [url] opens a pre-filled job-board search instead of a company page.
  final bool isSearchQuery;

  /// Serializes this portal using compact wire keys.
  Map<String, Object?> toJson() => <String, Object?>{
    'l': label,
    'u': url,
    if (isSearchQuery) 'q': true,
  };

  /// Deserializes a portal, ignoring unknown keys.
  factory RolePortal.fromJson(Map<String, Object?> json) {
    return RolePortal(
      label: _readString(json['l'], fallback: 'Careers'),
      url: _readString(json['u']),
      isSearchQuery: json['q'] == true,
    );
  }
}

/// A single tappable statement chip on a role card.
class StatementItem {
  const StatementItem({
    required this.id,
    required this.category,
    required this.text,
    this.taggedAxes = const <PreferenceAxis>[],
  });

  /// Stable statement identifier unique within its [RoleEntry].
  final String id;

  /// Card section where this statement renders.
  final StatementCategory category;

  /// Short concrete statement describing a duty, fit point, or tradeoff.
  final String text;

  /// Preference axes refined when the user marks this chip liked or disliked.
  final List<PreferenceAxis> taggedAxes;

  /// Serializes this statement using compact wire keys.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'c': category.name,
    't': text,
    if (taggedAxes.isNotEmpty) 'a': taggedAxes.map((a) => a.name).toList(),
  };

  /// Deserializes a statement, ignoring unknown keys or unrecognized axes.
  factory StatementItem.fromJson(Map<String, Object?> json) {
    final rawAxes = json['a'];
    final axes = <PreferenceAxis>[];
    if (rawAxes is List) {
      for (final entry in rawAxes) {
        final axis = PreferenceAxis.tryFromWire(entry);
        if (axis != null) axes.add(axis);
      }
    }
    return StatementItem(
      id: _readString(json['id'], fallback: 'st'),
      category: StatementCategory.fromWire(json['c']),
      text: _readString(json['t']),
      taggedAxes: List<PreferenceAxis>.unmodifiable(axes),
    );
  }
}

/// Classification separating sample career archetypes from live salaried
/// physics postings, summer research bridges, and hourly/engineering roles.
enum ListingCategory {
  sample('Sample Role · Watch'),
  salariedPhysics('Open Now · Salaried Physics'),
  summerBridge('Open Now · Summer Bridge'),
  hourlyOrEngineering('Open Now · Hourly / Engineering');

  const ListingCategory(this.badgeLabel);

  /// Short pill label shown on role cards and Track Explorer rows.
  final String badgeLabel;

  /// Parses a serialized category name, defaulting to [sample] if unknown.
  static ListingCategory fromWire(Object? raw, {bool isOpenFallback = false}) {
    if (raw is String) {
      for (final value in values) {
        if (value.name == raw) return value;
      }
    }
    return isOpenFallback ? salariedPhysics : sample;
  }
}

/// A concrete entry-level role entry, either seeded or custom-added.
class RoleEntry {
  const RoleEntry({
    required this.id,
    required this.track,
    required this.title,
    required this.company,
    required this.location,
    required this.isWestCoast,
    required this.isDefenseOrClearance,
    required this.portals,
    required this.axisPositions,
    required this.statements,
    this.salaryRange = '',
    this.workSetting = '',
    this.typicalSchedule = '',
    this.hiringWindow = '',
    this.keySkills = const <String>[],
    this.isOpenListing = false,
    this.listingCategory = ListingCategory.sample,
    this.applyDeadline = '',
    this.isCustom = false,
  });

  /// Immutable slug identifier (e.g. `tektronix-hardware-test`).
  final String id;

  /// Career track grouping this role.
  final CareerTrackId track;

  /// Concrete entry-level job title.
  final String title;

  /// Employer name or employer group.
  final String company;

  /// Metro areas or remote/hybrid region summary.
  final String location;

  /// Whether this role includes West Coast (CA, OR, WA) locations.
  final bool isWestCoast;

  /// Whether this role involves defense work, ITAR, or security clearances.
  final bool isDefenseOrClearance;

  /// One or more career portal or job-board search links.
  final List<RolePortal> portals;

  /// Normalized positions (`0.0..1.0`) across the five preference axes.
  final Map<PreferenceAxis, double> axisPositions;

  /// Tappable duty, fit, and tradeoff statements shown on the card.
  final List<StatementItem> statements;

  /// Estimated entry-level base salary range (e.g. `$76k-$92k/yr (est.)`).
  final String salaryRange;

  /// Typical physical work setting (e.g. `On-site hardware lab`, `Hybrid`).
  final String workSetting;

  /// Typical weekly schedule or cadence (e.g. `Standard ~40 hrs/wk`, `9/80`).
  final String typicalSchedule;

  /// Primary recruiting cadence (e.g. `Fall-Winter New-Grad`, `Spring Just-in-Time`).
  final String hiringWindow;

  /// Key technical and communication skills highlighted in postings.
  final List<String> keySkills;

  /// Whether this role is a verified currently open live requisition.
  final bool isOpenListing;

  /// Category distinguishing salaried physics roles, summer bridges, and
  /// hourly or engineering-heavy postings.
  final ListingCategory listingCategory;

  /// Application deadline or rolling status shown on open listings.
  final String applyDeadline;

  /// Whether this role was created by the user or imported via a `#b=` bundle.
  final bool isCustom;

  /// First portal URL normalized for deduplication, or empty if none exist.
  String get firstPortalUrlOrEmpty =>
      portals.isEmpty ? '' : portals.first.url.trim().toLowerCase();

  /// Serializes this role using compact wire keys.
  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'tr': track.name,
    'ti': title,
    'co': company,
    'lo': location,
    'wc': isWestCoast,
    'df': isDefenseOrClearance,
    'po': portals.map((p) => p.toJson()).toList(),
    'ax': <String, double>{
      for (final entry in axisPositions.entries) entry.key.name: entry.value,
    },
    'st': statements.map((s) => s.toJson()).toList(),
    if (salaryRange.isNotEmpty) 'sr': salaryRange,
    if (workSetting.isNotEmpty) 'ws': workSetting,
    if (typicalSchedule.isNotEmpty) 'sc': typicalSchedule,
    if (hiringWindow.isNotEmpty) 'hw': hiringWindow,
    if (keySkills.isNotEmpty) 'ks': keySkills,
    if (isOpenListing) 'ol': true,
    if (listingCategory != ListingCategory.sample) 'lc': listingCategory.name,
    if (applyDeadline.isNotEmpty) 'ad': applyDeadline,
    if (isCustom) 'cu': true,
  };

  /// Deserializes a role, ignoring unknown keys and clamping axis values.
  factory RoleEntry.fromJson(
    Map<String, Object?> json, {
    Map<PreferenceAxis, double>? fallbackAxes,
  }) {
    final portals = _parsePortals(json['po']);
    final statements = _parseStatements(json['st']);
    final axes = _parseAxisPositions(json['ax'], fallbackAxes);
    final skills = _parseStringList(json['ks']);
    return RoleEntry(
      id: _readString(json['id'], fallback: 'custom-role'),
      track: CareerTrackId.fromWire(json['tr']),
      title: _readString(json['ti'], fallback: 'Untitled Role'),
      company: _readString(json['co'], fallback: 'Unknown Employer'),
      location: _readString(json['lo']),
      isWestCoast: json['wc'] == true,
      isDefenseOrClearance: json['df'] == true,
      portals: List<RolePortal>.unmodifiable(portals),
      axisPositions: Map<PreferenceAxis, double>.unmodifiable(axes),
      statements: List<StatementItem>.unmodifiable(statements),
      salaryRange: _readString(json['sr']),
      workSetting: _readString(json['ws']),
      typicalSchedule: _readString(json['sc']),
      hiringWindow: _readString(json['hw']),
      keySkills: List<String>.unmodifiable(skills),
      isOpenListing: json['ol'] == true,
      listingCategory: ListingCategory.fromWire(
        json['lc'],
        isOpenFallback: json['ol'] == true,
      ),
      applyDeadline: _readString(json['ad']),
      isCustom: json['cu'] != false,
    );
  }
}

/// Recorded user reaction, statement highlights, rejection tags, and note.
class RoleReaction {
  const RoleReaction({
    this.verdict = ReactionVerdict.unrated,
    this.chips = const <String, ChipSentiment>{},
    this.reasons = const <RejectionReason>{},
    this.note = '',
  });

  /// Overall verdict for the role.
  final ReactionVerdict verdict;

  /// Map of `statementId -> sentiment` for non-neutral highlights.
  final Map<String, ChipSentiment> chips;

  /// Optional reasons selected when [verdict] is `maybe` or `hardNo`.
  final Set<RejectionReason> reasons;

  /// Free-text note attached to the role.
  final String note;

  /// Whether any reaction data has been entered for this role.
  bool get isEmpty =>
      verdict == ReactionVerdict.unrated &&
      chips.values.every((s) => s == ChipSentiment.neutral) &&
      reasons.isEmpty &&
      note.trim().isEmpty;

  /// Returns a copy with updated fields.
  RoleReaction copyWith({
    ReactionVerdict? verdict,
    Map<String, ChipSentiment>? chips,
    Set<RejectionReason>? reasons,
    String? note,
  }) {
    return RoleReaction(
      verdict: verdict ?? this.verdict,
      chips: chips ?? this.chips,
      reasons: reasons ?? this.reasons,
      note: note ?? this.note,
    );
  }

  /// Serializes this reaction using compact wire keys.
  Map<String, Object?> toJson() {
    final activeChips = <String, String>{
      for (final entry in chips.entries)
        if (entry.value != ChipSentiment.neutral) entry.key: entry.value.name,
    };
    return <String, Object?>{
      'v': verdict.name,
      if (activeChips.isNotEmpty) 'ch': activeChips,
      if (reasons.isNotEmpty) 're': reasons.map((r) => r.name).toList(),
      if (note.isNotEmpty) 'no': note,
    };
  }

  /// Deserializes a reaction with Postel's Law enum fallbacks.
  factory RoleReaction.fromJson(Map<String, Object?> json) {
    final chips = <String, ChipSentiment>{};
    final rawChips = json['ch'];
    if (rawChips is Map) {
      for (final entry in rawChips.entries) {
        if (entry.key is String) {
          final sentiment = ChipSentiment.fromWire(entry.value);
          if (sentiment != ChipSentiment.neutral) {
            chips[entry.key as String] = sentiment;
          }
        }
      }
    }
    final reasons = <RejectionReason>{};
    final rawReasons = json['re'];
    if (rawReasons is List) {
      for (final item in rawReasons) {
        reasons.add(RejectionReason.fromWire(item));
      }
    }
    return RoleReaction(
      verdict: ReactionVerdict.fromWire(json['v']),
      chips: Map<String, ChipSentiment>.unmodifiable(chips),
      reasons: Set<RejectionReason>.unmodifiable(reasons),
      note: _readString(json['no']),
    );
  }
}

/// Persisted and shareable state envelope (`schemaVersion == 1`).
class UserState {
  /// Current supported schema version.
  static const int currentSchemaVersion = 1;

  UserState({
    this.schemaVersion = currentSchemaVersion,
    Map<String, RoleReaction> reactions = const <String, RoleReaction>{},
    List<RoleEntry> customRoles = const <RoleEntry>[],
    Map<String, String> resumeEdits = const <String, String>{},
    Set<String> completedActionIds = const <String>{},
    Map<String, String> actionNotes = const <String, String>{},
    DateTime? updatedAtUtc,
  }) : reactions = Map<String, RoleReaction>.unmodifiable(reactions),
       customRoles = List<RoleEntry>.unmodifiable(customRoles),
       resumeEdits = Map<String, String>.unmodifiable(resumeEdits),
       completedActionIds = Set<String>.unmodifiable(completedActionIds),
       actionNotes = Map<String, String>.unmodifiable(actionNotes),
       updatedAtUtc = (updatedAtUtc ?? DateTime.now().toUtc()).toUtc();

  /// Wire and storage schema version (must equal `1`).
  final int schemaVersion;

  /// Reactions keyed by immutable `role.id`.
  final Map<String, RoleReaction> reactions;

  /// User-created or `#b=`-imported live postings.
  final List<RoleEntry> customRoles;

  /// Locally edited resume bullet overrides keyed by template ID.
  final Map<String, String> resumeEdits;

  /// Completed leaf IDs for the Action Plan checklist (`"ac"`).
  final Set<String> completedActionIds;

  /// Private per-item Action Plan notes keyed by `ActionPlanItem.id` (`"an"`).
  final Map<String, String> actionNotes;

  /// Last mutation timestamp in UTC.
  final DateTime updatedAtUtc;

  /// Returns an empty v1 state stamped at [timestampUtc].
  factory UserState.empty({DateTime? timestampUtc}) =>
      UserState(updatedAtUtc: timestampUtc ?? DateTime.now().toUtc());

  /// Returns a copy with updated fields.
  UserState copyWith({
    Map<String, RoleReaction>? reactions,
    List<RoleEntry>? customRoles,
    Map<String, String>? resumeEdits,
    Set<String>? completedActionIds,
    Map<String, String>? actionNotes,
    DateTime? updatedAtUtc,
  }) {
    return UserState(
      schemaVersion: schemaVersion,
      reactions: reactions ?? this.reactions,
      customRoles: customRoles ?? this.customRoles,
      resumeEdits: resumeEdits ?? this.resumeEdits,
      completedActionIds: completedActionIds ?? this.completedActionIds,
      actionNotes: actionNotes ?? this.actionNotes,
      updatedAtUtc: updatedAtUtc ?? DateTime.now().toUtc(),
    );
  }

  /// Serializes this state using compact wire keys.
  ///
  /// When [includeResumeEdits] is false, [resumeEdits] and [actionNotes] are
  /// omitted so private local notes stay local unless explicitly shared.
  /// [completedActionIds] is always included when non-empty so shared `#s=`
  /// snapshots report checklist progress.
  Map<String, Object?> toJson({bool includeResumeEdits = true}) {
    final compactReactions = <String, Object?>{
      for (final entry in reactions.entries)
        if (!entry.value.isEmpty) entry.key: entry.value.toJson(),
    };
    final sortedActions = completedActionIds.toList()..sort();
    return <String, Object?>{
      'sv': schemaVersion,
      'rx': compactReactions,
      if (customRoles.isNotEmpty)
        'cr': customRoles.map((r) => r.toJson()).toList(),
      if (includeResumeEdits && resumeEdits.isNotEmpty) 'rm': resumeEdits,
      if (sortedActions.isNotEmpty) 'ac': sortedActions,
      if (includeResumeEdits && actionNotes.isNotEmpty) 'an': actionNotes,
      'ts': updatedAtUtc.toUtc().toIso8601String(),
    };
  }

  /// Deserializes a v1 state map, ignoring unknown keys and defaulting missing fields.
  factory UserState.fromJson(
    Map<String, Object?> json, {
    Map<CareerTrackId, Map<PreferenceAxis, double>>? trackDefaults,
  }) {
    final sv = _readInt(json['sv'], fallback: currentSchemaVersion);
    final parsedTs = DateTime.tryParse(_readString(json['ts']))?.toUtc();
    return UserState(
      schemaVersion: sv,
      reactions: _parseReactions(json['rx']),
      customRoles: _parseCustomRoles(json['cr'], trackDefaults),
      resumeEdits: _parseResumeEdits(json['rm']),
      completedActionIds: _parseCompletedActionIds(json['ac']),
      actionNotes: _parseActionNotes(json['an']),
      updatedAtUtc:
          parsedTs ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

Map<String, RoleReaction> _parseReactions(Object? rawRx) {
  final reactions = <String, RoleReaction>{};
  if (rawRx is! Map) return reactions;
  for (final entry in rawRx.entries) {
    if (entry.key is! String || entry.value is! Map) continue;
    final parsed = RoleReaction.fromJson(_toStringKeyMap(entry.value as Map));
    if (!parsed.isEmpty) {
      reactions[entry.key as String] = parsed;
    }
  }
  return reactions;
}

List<RoleEntry> _parseCustomRoles(
  Object? rawCr,
  Map<CareerTrackId, Map<PreferenceAxis, double>>? trackDefaults,
) {
  final customRoles = <RoleEntry>[];
  if (rawCr is! List) return customRoles;
  for (final item in rawCr) {
    if (item is! Map) continue;
    final map = _toStringKeyMap(item);
    final track = CareerTrackId.fromWire(map['tr']);
    customRoles.add(
      RoleEntry.fromJson(map, fallbackAxes: trackDefaults?[track]),
    );
  }
  return customRoles;
}

Map<String, String> _parseResumeEdits(Object? rawRm) {
  final resumeEdits = <String, String>{};
  if (rawRm is! Map) return resumeEdits;
  for (final entry in rawRm.entries) {
    if (entry.key is String && entry.value is String) {
      resumeEdits[entry.key as String] = entry.value as String;
    }
  }
  return resumeEdits;
}

Set<String> _parseCompletedActionIds(Object? rawAc) {
  final ids = <String>{};
  if (rawAc is! List) return ids;
  for (final item in rawAc) {
    if (ids.length >= kMaxCompletedActionIds) break;
    if (item is! String) continue;
    final trimmed = item.trim();
    if (trimmed.isEmpty || trimmed.length > kMaxActionIdChars) continue;
    ids.add(trimmed);
  }
  return ids;
}

Map<String, String> _parseActionNotes(Object? rawAn) {
  final notes = <String, String>{};
  if (rawAn is! Map) return notes;
  for (final entry in rawAn.entries) {
    if (notes.length >= kMaxActionNoteEntries) break;
    if (entry.key is! String || entry.value is! String) continue;
    final key = (entry.key as String).trim();
    if (key.isEmpty || key.length > kMaxActionIdChars) continue;
    final clamped = clampActionNote(entry.value as String);
    if (clamped.trim().isEmpty) continue;
    notes[key] = clamped;
  }
  return notes;
}

/// Shareable bundle of curated postings encoded into `#b=` URL hashes.
class RoleBundle {
  const RoleBundle({
    this.schemaVersion = UserState.currentSchemaVersion,
    required this.bundleTitle,
    required this.roles,
  });

  /// Wire schema version (must equal `1`).
  final int schemaVersion;

  /// Human-readable title describing the curated batch.
  final String bundleTitle;

  /// Curated roles to append into `UserState.customRoles`.
  final List<RoleEntry> roles;

  /// Serializes this bundle using compact wire keys.
  Map<String, Object?> toJson() => <String, Object?>{
    'sv': schemaVersion,
    'bt': bundleTitle,
    'ro': roles.map((r) => r.toJson()).toList(),
  };

  /// Deserializes a v1 role bundle, ignoring unknown keys.
  factory RoleBundle.fromJson(
    Map<String, Object?> json, {
    Map<CareerTrackId, Map<PreferenceAxis, double>>? trackDefaults,
  }) {
    final roles = <RoleEntry>[];
    final rawRoles = json['ro'];
    if (rawRoles is List) {
      for (final item in rawRoles) {
        if (item is Map) {
          final map = _toStringKeyMap(item);
          final track = CareerTrackId.fromWire(map['tr']);
          roles.add(
            RoleEntry.fromJson(map, fallbackAxes: trackDefaults?[track]),
          );
        }
      }
    }
    return RoleBundle(
      schemaVersion: _readInt(
        json['sv'],
        fallback: UserState.currentSchemaVersion,
      ),
      bundleTitle: _readString(json['bt'], fallback: 'Shared Job Bundle'),
      roles: List<RoleEntry>.unmodifiable(roles),
    );
  }
}

/// Computed score and tie-break metadata for a single career track.
class TrackRanking {
  const TrackRanking({
    required this.track,
    required this.score,
    required this.ratedCount,
    required this.totalCount,
    required this.wouldTryCount,
    required this.maybeCount,
    required this.hardNoCount,
    required this.likedChipCount,
  });

  final CareerTrackId track;
  final double score;
  final int ratedCount;
  final int totalCount;
  final int wouldTryCount;
  final int maybeCount;
  final int hardNoCount;
  final int likedChipCount;
}

/// Aggregated preference signals computed by `PreferenceDecoder`.
class PreferenceProfile {
  const PreferenceProfile({
    required this.ratedCount,
    required this.totalCount,
    required this.hasClearPattern,
    required this.axisScores,
    required this.trackRankings,
    required this.guardrails,
  });

  final int ratedCount;
  final int totalCount;
  final bool hasClearPattern;

  /// Normalized score (`0.0..1.0`) per preference axis.
  final Map<PreferenceAxis, double> axisScores;

  /// All 8 tracks sorted from strongest to weakest signal.
  final List<TrackRanking> trackRankings;

  /// Non-axis dealbreakers (`hoursIntensity`, `travelShift`, `location`, `other`)
  /// mapped to the role titles flagged with each reason.
  final Map<RejectionReason, List<String>> guardrails;
}

/// Generic resume bullet template editable locally per finalist track.
class ResumeTemplate {
  const ResumeTemplate({
    required this.id,
    required this.trackAngle,
    required this.defaultBullet,
    required this.skillsToHighlight,
  });

  final String id;
  final String trackAngle;
  final String defaultBullet;
  final List<String> skillsToHighlight;
}

/// External job board or pre-filled query shown in `SearchTab`.
class SearchResource {
  const SearchResource({
    required this.title,
    required this.subtitle,
    required this.url,
    required this.category,
  });

  final String title;
  final String subtitle;
  final String url;
  final String category;
}

/// Geographic hiring hub summary shown in `SearchTab`.
class GeographicHub {
  const GeographicHub({
    required this.name,
    required this.region,
    required this.isWestCoast,
    required this.strengths,
  });

  final String name;
  final String region;
  final bool isWestCoast;
  final String strengths;
}

/// Monthly milestone in the December 2026 to June 2027 hiring schedule.
class HiringWaveMilestone {
  const HiringWaveMilestone({
    required this.timeframe,
    required this.goal,
    required this.actions,
  });

  final String timeframe;
  final String goal;
  final String actions;
}

/// Curated employer to watch when BS entry-level requisitions post on a rolling basis.
class TargetEmployer {
  const TargetEmployer({
    required this.name,
    required this.location,
    required this.focus,
    required this.boardLabel,
    required this.boardUrl,
  });

  final String name;
  final String location;
  final String focus;
  final String boardLabel;
  final String boardUrl;
}

/// Four-phase grouping for the interactive Action Plan checklist.
enum ActionPhase {
  sprint1Setup('Sprint 1', 'Dec 29 – Jan 10'),
  sprint2Resumes('Sprint 2', 'Jan 11 – Jan 25'),
  sprint3Outreach('Sprint 3', 'Jan 26 – Feb 15'),
  spring2027('Spring 2027', 'Feb 16 – Jun 2027');

  const ActionPhase(this.label, this.window);

  /// Short chip and section title.
  final String label;

  /// Human-readable date range for the sprint.
  final String window;
}

/// Checkable sub-step nested inside an [ActionPlanItem].
class ActionSubStep {
  const ActionSubStep({required this.id, required this.label});

  final String id;
  final String label;
}

/// Copyable PII-free template block rendered inside an expanded [ActionPlanItem].
class ActionCopyTemplate {
  const ActionCopyTemplate({required this.title, required this.body});

  final String title;
  final String body;
}

/// Checkable item displayed in `PlanTab`.
class ActionPlanItem {
  const ActionPlanItem({
    required this.id,
    required this.phase,
    required this.title,
    required this.timeframe,
    required this.summary,
    required this.details,
    this.subSteps = const <ActionSubStep>[],
    this.links = const <RolePortal>[],
    this.templates = const <ActionCopyTemplate>[],
  });

  final String id;
  final ActionPhase phase;
  final String title;
  final String timeframe;
  final String summary;
  final List<String> details;
  final List<ActionSubStep> subSteps;
  final List<RolePortal> links;
  final List<ActionCopyTemplate> templates;

  /// Leaf completion IDs persisted in `UserState.completedActionIds` (`"ac"`).
  Iterable<String> get leafIds =>
      subSteps.isEmpty ? <String>[id] : subSteps.map((s) => s.id);
}

Map<String, Object?> _toStringKeyMap(Map<dynamic, dynamic> raw) =>
    <String, Object?>{
      for (final entry in raw.entries)
        if (entry.key is String) entry.key as String: entry.value,
    };

String _readString(Object? value, {String fallback = ''}) =>
    value is String ? value : fallback;

int _readInt(Object? value, {required int fallback}) =>
    value is int ? value : fallback;

List<String> _parseStringList(Object? raw) {
  final result = <String>[];
  if (raw is List) {
    for (final item in raw) {
      if (item is String && item.trim().isNotEmpty) {
        result.add(item.trim());
      }
    }
  }
  return result;
}

List<RolePortal> _parsePortals(Object? raw) {
  final result = <RolePortal>[];
  if (raw is List) {
    for (final item in raw) {
      if (item is Map) {
        result.add(RolePortal.fromJson(_toStringKeyMap(item)));
      }
    }
  }
  return result;
}

List<StatementItem> _parseStatements(Object? raw) {
  final result = <StatementItem>[];
  if (raw is List) {
    for (final item in raw) {
      if (item is Map) {
        result.add(StatementItem.fromJson(_toStringKeyMap(item)));
      }
    }
  }
  return result;
}

Map<PreferenceAxis, double> _parseAxisPositions(
  Object? raw,
  Map<PreferenceAxis, double>? fallback,
) {
  final result = <PreferenceAxis, double>{
    for (final axis in PreferenceAxis.values)
      axis: (fallback?[axis] ?? 0.5).clamp(0.0, 1.0),
  };
  if (raw is Map) {
    for (final entry in raw.entries) {
      final axis = PreferenceAxis.tryFromWire(entry.key);
      if (axis != null && entry.value is num) {
        result[axis] = (entry.value as num).toDouble().clamp(0.0, 1.0);
      }
    }
  }
  return result;
}
