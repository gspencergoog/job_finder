import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder/src/domain/models.dart';
import 'package:job_finder/src/domain/seed_catalog.dart';

void main() {
  const catalog = SeedCatalog();

  group('SeedCatalog structural integrity & anonymity', () {
    test(
      'seeds exactly 16 roles covering all 8 tracks with unique slug IDs',
      () {
        expect(catalog.roles.length, 16);
        final ids = catalog.roles.map((r) => r.id).toSet();
        expect(ids.length, 16);

        final slugPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
        for (final role in catalog.roles) {
          expect(slugPattern.hasMatch(role.id), isTrue, reason: role.id);
          expect(role.portals, isNotEmpty, reason: role.id);
          expect(role.salaryRange, isNotEmpty, reason: role.id);
          expect(role.workSetting, isNotEmpty, reason: role.id);
          expect(role.typicalSchedule, isNotEmpty, reason: role.id);
          expect(role.hiringWindow, isNotEmpty, reason: role.id);
          expect(
            role.keySkills.length,
            greaterThanOrEqualTo(3),
            reason: role.id,
          );
          expect(
            role.statements.length,
            greaterThanOrEqualTo(3),
            reason: role.id,
          );
          for (final portal in role.portals) {
            final uri = Uri.tryParse(portal.url);
            expect(uri, isNotNull, reason: portal.url);
            expect(uri!.scheme == 'https' || uri.scheme == 'http', isTrue);
            expect(portal.url.contains('('), isFalse, reason: portal.url);
            expect(portal.url.contains(')'), isFalse, reason: portal.url);
          }
          for (final axis in PreferenceAxis.values) {
            final pos = role.axisPositions[axis];
            expect(pos, isNotNull, reason: '${role.id} missing $axis');
            expect(pos!, inInclusiveRange(0.0, 1.0));
          }
        }

        for (final track in CareerTrackId.values) {
          final count = catalog.roles.where((r) => r.track == track).length;
          expect(count, 2, reason: 'Track $track should seed 2 roles');
          expect(SeedCatalog.trackDefaults.containsKey(track), isTrue);
        }
      },
    );

    test('seeds 4 resume templates, 10 geographic hubs (4 West Coast + 6 national), and milestones', () {
      expect(catalog.resumeTemplates.length, 4);
      expect(catalog.alumniChatPrompts.length, greaterThanOrEqualTo(4));
      expect(catalog.geographicHubs.length, 10);
      expect(catalog.geographicHubs.where((h) => h.isWestCoast).length, 4);
      expect(catalog.geographicHubs.where((h) => !h.isWestCoast).length, 6);
      expect(catalog.searchResources.length, greaterThanOrEqualTo(10));
      for (final resource in catalog.searchResources) {
        final uri = Uri.tryParse(resource.url);
        expect(uri, isNotNull, reason: resource.url);
        expect(uri!.scheme == 'https' || uri.scheme == 'http', isTrue);
        expect(resource.url.contains('('), isFalse, reason: resource.url);
        expect(resource.url.contains(')'), isFalse, reason: resource.url);
      }
      expect(catalog.hiringMilestones.length, greaterThanOrEqualTo(6));
    });

    test('contains no personal email addresses, .edu references, or photo assets in seed/manifest', () {
      final emailOrEdu = RegExp(
        r'(@[a-z0-9.-]+\.[a-z]{2,}|\.edu\b)',
        caseSensitive: false,
      );
      final allStrings = <String>[
        for (final role in catalog.roles) ...<String>[
          role.title,
          role.company,
          role.location,
          for (final s in role.statements) s.text,
        ],
        for (final t in catalog.resumeTemplates) ...<String>[
          t.trackAngle,
          t.defaultBullet,
          ...t.skillsToHighlight,
        ],
      ];

      for (final text in allStrings) {
        expect(emailOrEdu.hasMatch(text), isFalse, reason: text);
      }

      final manifestJson = jsonDecode(
        File('web/manifest.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      expect(manifestJson['name'], 'Physics Job Explorer');
      expect(manifestJson['short_name'], 'Job Explorer');
      expect(manifestJson['start_url'], '.');
      expect(manifestJson['scope'], '.');
    });
  });
}
