import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder/src/domain/models.dart';
import 'package:job_finder/src/domain/preference_decoder.dart';
import 'package:job_finder/src/domain/seed_catalog.dart';

void main() {
  const catalog = SeedCatalog();
  const decoder = PreferenceDecoder();

  group('PreferenceDecoder', () {
    test('returns neutral axes and Early Signal when unrated', () {
      final profile = decoder.evaluate(catalog.roles, UserState.empty());

      expect(profile.ratedCount, 0);
      expect(profile.totalCount, 16);
      expect(profile.hasClearPattern, isFalse);
      for (final axis in PreferenceAxis.values) {
        expect(profile.axisScores[axis], closeTo(0.5, 1e-6));
      }
      expect(profile.guardrails, isEmpty);
      expect(profile.trackRankings.length, CareerTrackId.values.length);
    });

    test('centers 0.0-pole roles to pull hardwareVsCode toward hardware on wouldTry', () {
      final state = UserState(
        reactions: const <String, RoleReaction>{
          'tektronix-hardware-test': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
          'nlight-photonics-test': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
        },
      );
      final profile = decoder.evaluate(catalog.roles, state);

      expect(profile.axisScores[PreferenceAxis.hardwareVsCode]!, lessThan(0.3));
      expect(profile.axisScores[PreferenceAxis.labVsDesk]!, lessThan(0.3));
    });

    test(
      'isolates hoursIntensity rejection without penalizing hardwareVsCode',
      () {
        final baseState = UserState(
          reactions: const <String, RoleReaction>{
            'tektronix-hardware-test': RoleReaction(
              verdict: ReactionVerdict.wouldTry,
            ),
          },
        );
        final baseProfile = decoder.evaluate(catalog.roles, baseState);

        final withSpaceXRejected = UserState(
          reactions: const <String, RoleReaction>{
            'tektronix-hardware-test': RoleReaction(
              verdict: ReactionVerdict.wouldTry,
            ),
            'blueorigin-spacex-test': RoleReaction(
              verdict: ReactionVerdict.hardNo,
              reasons: <RejectionReason>{RejectionReason.hoursIntensity},
            ),
          },
        );
        final isolatedProfile = decoder.evaluate(
          catalog.roles,
          withSpaceXRejected,
        );

        expect(
          isolatedProfile.axisScores[PreferenceAxis.hardwareVsCode],
          closeTo(baseProfile.axisScores[PreferenceAxis.hardwareVsCode]!, 1e-6),
        );
        expect(
          isolatedProfile.guardrails[RejectionReason.hoursIntensity],
          contains('New Graduate Test Engineer (Blue Origin / SpaceX)'),
        );
      },
    );

    test(
      'pulls commercialVsDefense toward commercial on defenseClearance hardNo',
      () {
        final state = UserState(
          reactions: const <String, RoleReaction>{
            'northrop-lockheed-modsim': RoleReaction(
              verdict: ReactionVerdict.hardNo,
              reasons: <RejectionReason>{RejectionReason.defenseClearance},
            ),
          },
        );
        final profile = decoder.evaluate(catalog.roles, state);

        expect(
          profile.axisScores[PreferenceAxis.commercialVsDefense]!,
          lessThan(0.25),
        );
        expect(profile.guardrails, isEmpty);
      },
    );

    test('applies chip refinement clamped per role and switches to Clear Pattern at 4 rated', () {
      final state = UserState(
        reactions: const <String, RoleReaction>{
          'tektronix-hardware-test': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
            chips: <String, ChipSentiment>{
              't1-r1-s1': ChipSentiment.liked,
              't1-r1-s2': ChipSentiment.liked,
            },
          ),
          'apple-hardware-validation': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
          'keysight-applications': RoleReaction(verdict: ReactionVerdict.maybe),
          'data-risk-analyst': RoleReaction(verdict: ReactionVerdict.hardNo),
        },
      );
      final profile = decoder.evaluate(catalog.roles, state);

      expect(profile.ratedCount, 4);
      expect(profile.hasClearPattern, isTrue);
      expect(profile.trackRankings.first.track, CareerTrackId.hardwareTest);
      expect(profile.trackRankings.first.wouldTryCount, 2);
      expect(profile.trackRankings.first.likedChipCount, 2);
    });

    test('breaks track ties deterministically by wouldTry, likedChipCount, then trackIndex', () {
      final state = UserState(
        reactions: const <String, RoleReaction>{
          'tektronix-hardware-test': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
          'quartus-optical-engineer': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
            chips: <String, ChipSentiment>{'t2-r3-s1': ChipSentiment.liked},
          ),
        },
      );
      final profile = decoder.evaluate(catalog.roles, state);

      expect(profile.trackRankings[0].track, CareerTrackId.opticsPhotonics);
      expect(profile.trackRankings[1].track, CareerTrackId.hardwareTest);
    });

    test('includes custom roles using their track-default axis positions', () {
      final customRole = RoleEntry(
        id: 'custom-software-1',
        track: CareerTrackId.softwareData,
        title: 'Simulation Developer',
        company: 'Acme Robotics',
        location: 'Seattle, WA',
        isWestCoast: true,
        isDefenseOrClearance: false,
        portals: const <RolePortal>[
          RolePortal(label: 'Careers', url: 'https://example.com/jobs'),
        ],
        axisPositions: SeedCatalog.trackDefaults[CareerTrackId.softwareData]!,
        statements: const <StatementItem>[],
        isCustom: true,
      );
      final roles = <RoleEntry>[...catalog.roles, customRole];
      final state = UserState(
        reactions: const <String, RoleReaction>{
          'custom-software-1': RoleReaction(verdict: ReactionVerdict.wouldTry),
        },
        customRoles: <RoleEntry>[customRole],
      );

      final profile = decoder.evaluate(roles, state);
      expect(
        profile.axisScores[PreferenceAxis.hardwareVsCode]!,
        greaterThan(0.7),
      );
      expect(profile.trackRankings.first.track, CareerTrackId.softwareData);
    });
  });
}
