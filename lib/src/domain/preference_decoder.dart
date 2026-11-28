/// Deterministic 5-axis preference decoder with reason-tag isolation.
library;

import 'models.dart';

/// Evaluates user reactions across seeded and custom roles to produce ranked
/// tracks, 5-axis scores, and non-axis dealbreaker guardrails.
class PreferenceDecoder {
  const PreferenceDecoder();

  /// Minimum number of rated roles required before reporting a clear pattern.
  static const int clearPatternThreshold = 4;

  static const double _wouldTryWeight = 2.0;
  static const double _maybeWeight = 0.5;
  static const double _hardNoWeight = -1.5;
  static const double _chipDelta = 0.4;
  static const double _roleAxisClamp = 2.5;
  static const double _unratedTrackScore = -999.0;

  /// Computes a [PreferenceProfile] from [roles] and [state].
  PreferenceProfile evaluate(List<RoleEntry> roles, UserState state) {
    final axisSums = <PreferenceAxis, double>{
      for (final axis in PreferenceAxis.values) axis: 0.0,
    };
    final axisAbsTotals = <PreferenceAxis, double>{
      for (final axis in PreferenceAxis.values) axis: 0.0,
    };
    final guardrails = <RejectionReason, List<String>>{};
    var ratedCount = 0;

    for (final role in roles) {
      final reaction = state.reactions[role.id];
      if (reaction == null || reaction.isEmpty) continue;
      if (reaction.verdict != ReactionVerdict.unrated) {
        ratedCount++;
      }
      _accumulateRoleAxes(role, reaction, axisSums, axisAbsTotals);
      _recordGuardrails(role, reaction, guardrails);
    }

    final axisScores = <PreferenceAxis, double>{
      for (final axis in PreferenceAxis.values)
        axis: _normalizeAxis(axisSums[axis]!, axisAbsTotals[axis]!),
    };
    final trackRankings = _rankTracks(roles, state);
    final immutableGuardrails = <RejectionReason, List<String>>{
      for (final entry in guardrails.entries)
        entry.key: List<String>.unmodifiable(entry.value),
    };

    return PreferenceProfile(
      ratedCount: ratedCount,
      totalCount: roles.length,
      hasClearPattern: ratedCount >= clearPatternThreshold,
      axisScores: Map<PreferenceAxis, double>.unmodifiable(axisScores),
      trackRankings: List<TrackRanking>.unmodifiable(trackRankings),
      guardrails: Map<RejectionReason, List<String>>.unmodifiable(
        immutableGuardrails,
      ),
    );
  }

  void _accumulateRoleAxes(
    RoleEntry role,
    RoleReaction reaction,
    Map<PreferenceAxis, double> axisSums,
    Map<PreferenceAxis, double> axisAbsTotals,
  ) {
    final roleDeltas = <PreferenceAxis, double>{
      for (final axis in PreferenceAxis.values) axis: 0.0,
    };
    final roleWeights = <PreferenceAxis, double>{
      for (final axis in PreferenceAxis.values) axis: 0.0,
    };

    _applyVerdictToRoleAxes(role, reaction, roleDeltas, roleWeights);
    _applyChipsToRoleAxes(role, reaction, roleDeltas, roleWeights);

    for (final axis in PreferenceAxis.values) {
      final clamped = roleDeltas[axis]!.clamp(-_roleAxisClamp, _roleAxisClamp);
      axisSums[axis] = axisSums[axis]! + clamped;
      axisAbsTotals[axis] = axisAbsTotals[axis]! + roleWeights[axis]!;
    }
  }

  void _applyVerdictToRoleAxes(
    RoleEntry role,
    RoleReaction reaction,
    Map<PreferenceAxis, double> roleDeltas,
    Map<PreferenceAxis, double> roleWeights,
  ) {
    final verdict = reaction.verdict;
    if (verdict == ReactionVerdict.unrated) return;

    final isolateByReason =
        (verdict == ReactionVerdict.hardNo ||
            verdict == ReactionVerdict.maybe) &&
        reaction.reasons.isNotEmpty;

    if (isolateByReason) {
      final magnitude = verdict == ReactionVerdict.hardNo ? 1.5 : 0.5;
      _applyReasonAxisPulls(
        reaction.reasons,
        magnitude,
        roleDeltas,
        roleWeights,
      );
      return;
    }

    final weight = _verdictWeight(verdict);
    final absWeight = weight.abs();
    for (final axis in PreferenceAxis.values) {
      final pos = role.axisPositions[axis] ?? 0.5;
      final centered = (pos - 0.5) * 2.0;
      roleDeltas[axis] = roleDeltas[axis]! + (weight * centered);
      roleWeights[axis] = roleWeights[axis]! + (absWeight * centered.abs());
    }
  }

  void _applyReasonAxisPulls(
    Set<RejectionReason> reasons,
    double magnitude,
    Map<PreferenceAxis, double> roleDeltas,
    Map<PreferenceAxis, double> roleWeights,
  ) {
    for (final reason in reasons) {
      final pull = _axisPullForReason(reason);
      if (pull == null) continue;
      final (axis, direction) = pull;
      roleDeltas[axis] = roleDeltas[axis]! + (direction * magnitude);
      roleWeights[axis] = roleWeights[axis]! + magnitude;
    }
  }

  /// Maps axis-linked rejection reasons to `(axis, direction)` where `-1.0`
  /// pulls toward the `0.0` pole and `+1.0` pulls toward the `1.0` pole.
  (PreferenceAxis, double)? _axisPullForReason(RejectionReason reason) {
    return switch (reason) {
      RejectionReason.defenseClearance => (
        PreferenceAxis.commercialVsDefense,
        -1.0,
      ),
      RejectionReason.labBound => (PreferenceAxis.labVsDesk, 1.0),
      RejectionReason.deskBound => (PreferenceAxis.labVsDesk, -1.0),
      RejectionReason.hoursIntensity ||
      RejectionReason.travelShift ||
      RejectionReason.location ||
      RejectionReason.other => null,
    };
  }

  void _applyChipsToRoleAxes(
    RoleEntry role,
    RoleReaction reaction,
    Map<PreferenceAxis, double> roleDeltas,
    Map<PreferenceAxis, double> roleWeights,
  ) {
    if (reaction.chips.isEmpty) return;
    final statementsById = <String, StatementItem>{
      for (final statement in role.statements) statement.id: statement,
    };
    for (final entry in reaction.chips.entries) {
      final sentiment = entry.value;
      if (sentiment == ChipSentiment.neutral) continue;
      final statement = statementsById[entry.key];
      if (statement == null) continue;
      final delta = sentiment == ChipSentiment.liked ? _chipDelta : -_chipDelta;
      for (final axis in statement.taggedAxes) {
        final pos = role.axisPositions[axis] ?? 0.5;
        final centered = (pos - 0.5) * 2.0;
        roleDeltas[axis] = roleDeltas[axis]! + (delta * centered);
        roleWeights[axis] = roleWeights[axis]! + (_chipDelta * centered.abs());
      }
    }
  }

  void _recordGuardrails(
    RoleEntry role,
    RoleReaction reaction,
    Map<RejectionReason, List<String>> guardrails,
  ) {
    if (reaction.verdict != ReactionVerdict.hardNo &&
        reaction.verdict != ReactionVerdict.maybe) {
      return;
    }
    final roleLabel = '${role.title} (${role.company})';
    for (final reason in reaction.reasons) {
      if (_axisPullForReason(reason) != null) continue;
      guardrails.putIfAbsent(reason, () => <String>[]).add(roleLabel);
    }
  }

  double _normalizeAxis(double sumDelta, double totalAbsWeight) {
    final denom = totalAbsWeight > 1.0 ? totalAbsWeight : 1.0;
    return (0.5 + (sumDelta / denom) * 0.5).clamp(0.0, 1.0);
  }

  List<TrackRanking> _rankTracks(List<RoleEntry> roles, UserState state) {
    final rankings = <TrackRanking>[];
    for (final track in CareerTrackId.values) {
      final trackRoles = roles.where((r) => r.track == track).toList();
      rankings.add(_scoreTrack(track, trackRoles, state));
    }
    rankings.sort(_compareTrackRankings);
    return rankings;
  }

  TrackRanking _scoreTrack(
    CareerTrackId track,
    List<RoleEntry> trackRoles,
    UserState state,
  ) {
    var scoreSum = 0.0;
    var rated = 0;
    var wouldTry = 0;
    var maybe = 0;
    var hardNo = 0;
    var likedChips = 0;

    for (final role in trackRoles) {
      final reaction = state.reactions[role.id];
      if (reaction == null) continue;
      final roleLiked = reaction.chips.values
          .where((s) => s == ChipSentiment.liked)
          .length;
      final roleDisliked = reaction.chips.values
          .where((s) => s == ChipSentiment.disliked)
          .length;
      likedChips += roleLiked;
      if (reaction.verdict == ReactionVerdict.unrated) continue;

      rated++;
      switch (reaction.verdict) {
        case ReactionVerdict.wouldTry:
          wouldTry++;
        case ReactionVerdict.maybe:
          maybe++;
        case ReactionVerdict.hardNo:
          hardNo++;
        case ReactionVerdict.unrated:
          break;
      }
      scoreSum +=
          _verdictWeight(reaction.verdict) +
          _chipDelta * (roleLiked - roleDisliked);
    }

    final avgScore = rated > 0 ? scoreSum / rated : _unratedTrackScore;
    return TrackRanking(
      track: track,
      score: avgScore,
      ratedCount: rated,
      totalCount: trackRoles.length,
      wouldTryCount: wouldTry,
      maybeCount: maybe,
      hardNoCount: hardNo,
      likedChipCount: likedChips,
    );
  }

  int _compareTrackRankings(TrackRanking a, TrackRanking b) {
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    final byWouldTry = b.wouldTryCount.compareTo(a.wouldTryCount);
    if (byWouldTry != 0) return byWouldTry;
    final byLiked = b.likedChipCount.compareTo(a.likedChipCount);
    if (byLiked != 0) return byLiked;
    return a.track.index.compareTo(b.track.index);
  }

  double _verdictWeight(ReactionVerdict verdict) => switch (verdict) {
    ReactionVerdict.wouldTry => _wouldTryWeight,
    ReactionVerdict.maybe => _maybeWeight,
    ReactionVerdict.hardNo => _hardNoWeight,
    ReactionVerdict.unrated => 0.0,
  };
}
