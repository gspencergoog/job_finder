import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder/src/domain/models.dart';
import 'package:job_finder/src/domain/seed_catalog.dart';
import 'package:job_finder/src/domain/snapshot_codec.dart';

void main() {
  const codec = DefaultSnapshotCodec();

  group('DefaultSnapshotCodec', () {
    test('decodes golden v1 fixture losslessly', () {
      final raw = File('test/fixtures/user_state_v1.json').readAsStringSync();
      final result = codec.decodeJson(raw);

      expect(result, isA<DecodeOk<UserState>>());
      final state = (result as DecodeOk<UserState>).value;
      expect(state.schemaVersion, 1);
      expect(state.reactions.length, 3);
      expect(
        state.reactions['tektronix-hardware-test']?.verdict,
        ReactionVerdict.wouldTry,
      );
      expect(
        state.reactions['blueorigin-spacex-test']?.reasons,
        containsAll(<RejectionReason>[
          RejectionReason.hoursIntensity,
          RejectionReason.defenseClearance,
        ]),
      );
      expect(state.customRoles.length, 1);
      expect(state.resumeEdits['hardware-test'], isNotEmpty);
      expect(state.completedActionIds, isEmpty);
      expect(state.actionNotes, isEmpty);
    });

    test('round-trips 28 rated roles plus completed actions under 2,000 characters and omits private notes by default', () {
      const catalog = SeedCatalog();
      final reactions = <String, RoleReaction>{
        for (final role in catalog.roles)
          role.id: RoleReaction(
            verdict: ReactionVerdict.wouldTry,
            chips: <String, ChipSentiment>{
              role.statements.first.id: ChipSentiment.liked,
            },
            note: 'Interesting role',
          ),
      };
      final allActionLeaves = <String>{
        for (final item in catalog.actionPlanItems) ...item.leafIds,
      };
      final state = UserState(
        reactions: reactions,
        resumeEdits: const <String, String>{
          'hardware-test': 'Private local resume draft',
        },
        completedActionIds: allActionLeaves,
        actionNotes: const <String, String>{
          'p1-lbnl-atlas': 'Private professor contact note',
        },
        updatedAtUtc: DateTime.utc(2026, 11, 28, 12),
      );

      final encoded = codec.encodeSnapshot(state);
      expect(encoded, isA<EncodeUrlOk>());
      final fragment = (encoded as EncodeUrlOk).hashFragment;
      expect(fragment.startsWith('#s='), isTrue);
      expect(fragment.length, lessThanOrEqualTo(2000));

      final decoded = codec.decodeSnapshot(fragment);
      expect(decoded, isA<DecodeOk<UserState>>());
      final roundTripped = (decoded as DecodeOk<UserState>).value;
      expect(roundTripped.reactions.length, 28);
      expect(roundTripped.resumeEdits, isEmpty);
      expect(roundTripped.completedActionIds, equals(allActionLeaves));
      expect(roundTripped.actionNotes, isEmpty);
    });

    test(
      'enforces action ID length/count caps and omits empty ac/an wire keys',
      () {
        final emptyJson = UserState.empty().toJson();
        expect(emptyJson.containsKey('ac'), isFalse);
        expect(emptyJson.containsKey('an'), isFalse);

        final decoded = codec.decodeJson(
          jsonEncode(<String, Object?>{
            'sv': 1,
            'rx': <String, Object?>{},
            'ac': <Object?>[
              'p1-suli-1',
              '',
              'a' * 65,
              ...List<String>.generate(210, (i) => 'leaf-$i'),
            ],
            'an': <String, Object?>{
              'p1-suli': 'x' * 600,
              '': 'ignored',
              'k' * 65: 'ignored',
              'p1-alerts': '   ',
            },
            'ts': '2026-12-29T00:00:00Z',
          }),
        );
        expect(decoded, isA<DecodeOk<UserState>>());
        final parsed = (decoded as DecodeOk<UserState>).value;
        expect(parsed.completedActionIds.length, kMaxCompletedActionIds);
        expect(parsed.actionNotes.keys, equals(<String>['p1-suli']));
        expect(parsed.actionNotes['p1-suli']!.length, kMaxActionNoteChars);
      },
    );

    test('includes resumeEdits when opted in for encodeJson', () {
      final state = UserState(
        resumeEdits: const <String, String>{
          'leadership': 'Custom leadership bullet',
        },
      );
      final defaultJson = codec.encodeJson(state);
      final optedInJson = codec.encodeJson(state, includeResumeEdits: true);

      expect(defaultJson, isNot(contains('Custom leadership bullet')));
      expect(optedInJson, contains('Custom leadership bullet'));
    });

    test('strips whitespace and Markdown code fences in decodeJson', () {
      final state = UserState(
        reactions: const <String, RoleReaction>{
          'keysight-applications': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
        },
      );
      final emailBody = '\n  ```json\n${codec.encodeJson(state)}\n```  \n';
      final decoded = codec.decodeJson(emailBody);

      expect(decoded, isA<DecodeOk<UserState>>());
      final parsed = (decoded as DecodeOk<UserState>).value;
      expect(
        parsed.reactions['keysight-applications']?.verdict,
        ReactionVerdict.wouldTry,
      );
    });

    test('ignores unknown JSON keys and maps unknown enums via Postel law', () {
      const payload = '''
      {
        "sv": 1,
        "futureTopField": "ignored",
        "rx": {
          "keysight-applications": {
            "v": "hardNo",
            "ch": {"t4-r7-s1": "futureSentiment"},
            "re": ["brandNewReason"],
            "extraReactionKey": 42
          }
        },
        "ts": "2026-11-28T00:00:00Z"
      }
      ''';
      final decoded = codec.decodeJson(payload);
      expect(decoded, isA<DecodeOk<UserState>>());
      final reaction = (decoded as DecodeOk<UserState>)
          .value
          .reactions['keysight-applications']!;
      expect(reaction.reasons, contains(RejectionReason.other));
      expect(reaction.chips, isEmpty);
    });

    test('rejects schemaVersion > 1 with unsupportedSchema', () {
      const payload = '{"sv": 2, "rx": {}, "ts": "2027-01-01T00:00:00Z"}';
      final decoded = codec.decodeJson(payload);
      expect(decoded, isA<DecodeErr<UserState>>());
      expect(
        (decoded as DecodeErr<UserState>).kind,
        CodecErrorKind.unsupportedSchema,
      );
    });

    test(
      'returns EncodeOverflowToJson when encoded #s= exceeds 2,000 characters',
      () {
        final rng = Random(42);
        String randomToken(int length) {
          const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
          return List<String>.generate(
            length,
            (_) => chars[rng.nextInt(chars.length)],
          ).join();
        }

        final hugeCustomRoles = List<RoleEntry>.generate(
          25,
          (i) => RoleEntry(
            id: 'custom-role-$i-${randomToken(8)}',
            track: CareerTrackId.hardwareTest,
            title: 'Engineer ${randomToken(24)}',
            company: 'Company ${randomToken(18)}',
            location: 'City ${randomToken(14)}',
            isWestCoast: true,
            isDefenseOrClearance: false,
            portals: <RolePortal>[
              RolePortal(
                label: 'Portal $i',
                url: 'https://example.com/${randomToken(32)}',
              ),
            ],
            axisPositions:
                SeedCatalog.trackDefaults[CareerTrackId.hardwareTest]!,
            statements: <StatementItem>[
              StatementItem(
                id: 'c-$i-s1',
                category: StatementCategory.typicalTuesday,
                text: 'Duty ${randomToken(80)}',
              ),
            ],
            isCustom: true,
          ),
        );
        final encoded = codec.encodeSnapshot(
          UserState(customRoles: hugeCustomRoles),
        );
        expect(encoded, isA<EncodeOverflowToJson>());
        final overflow = encoded as EncodeOverflowToJson;
        expect(overflow.encodedChars, greaterThan(2000));
        expect(
          codec.decodeJson(overflow.jsonFallback),
          isA<DecodeOk<UserState>>(),
        );
      },
    );

    test('round-trips RoleBundle via #b= hash', () {
      final bundle = RoleBundle(
        bundleTitle: 'Spring Optics Leads',
        roles: <RoleEntry>[
          RoleEntry(
            id: 'custom-thorlabs-optics',
            track: CareerTrackId.opticsPhotonics,
            title: 'Optical Test Engineer',
            company: 'Thorlabs',
            location: 'Newton, NJ',
            isWestCoast: false,
            isDefenseOrClearance: false,
            portals: const <RolePortal>[
              RolePortal(
                label: 'Thorlabs',
                url: 'https://www.thorlabs.com/careers',
              ),
            ],
            axisPositions:
                SeedCatalog.trackDefaults[CareerTrackId.opticsPhotonics]!,
            statements: const <StatementItem>[],
            isCustom: true,
          ),
        ],
      );
      final encoded = codec.encodeBundle(bundle);
      expect(encoded, isA<EncodeUrlOk>());
      final fragment = (encoded as EncodeUrlOk).hashFragment;
      expect(fragment.startsWith('#b='), isTrue);

      final decoded = codec.decodeBundle(fragment);
      expect(decoded, isA<DecodeOk<RoleBundle>>());
      expect((decoded as DecodeOk<RoleBundle>).value.roles.length, 1);
    });

    test('rejects incoming hash fragments over 4,096 characters', () {
      final oversized = '#s=${'A' * 4200}';
      final decoded = codec.decodeSnapshot(oversized);
      expect(decoded, isA<DecodeErr<UserState>>());
      expect(
        (decoded as DecodeErr<UserState>).kind,
        CodecErrorKind.payloadTooLarge,
      );
    });

    test('rejects zlib decompression bombs exceeding 256 KB', () {
      // 350 KB of repeated spaces compresses to a tiny zlib payload (~400 bytes).
      final bombBytes = utf8.encode(' ' * 350000);
      final compressed = const ZLibEncoder().encodeBytes(bombBytes);
      final token = base64UrlEncode(compressed).replaceAll('=', '');
      expect(token.length, lessThan(4096));

      final decoded = codec.decodeSnapshot('#s=$token');
      expect(decoded, isA<DecodeErr<UserState>>());
      expect(
        (decoded as DecodeErr<UserState>).kind,
        CodecErrorKind.payloadTooLarge,
      );
    });
  });
}
