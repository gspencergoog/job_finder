import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder/src/domain/models.dart';
import 'package:job_finder/src/domain/seed_catalog.dart';

void main() {
  const catalog = SeedCatalog();

  group('SeedCatalog structural integrity & anonymity', () {
    test('seeds 16 sample roles plus 12 verified open 2027 listings across 3 categories and all 8 tracks', () {
      expect(catalog.sampleRoles.length, 16);
      expect(catalog.openListings.length, 12);
      expect(
        catalog.openListings
            .where((r) => r.listingCategory == ListingCategory.salariedPhysics)
            .length,
        5,
      );
      expect(
        catalog.openListings
            .where((r) => r.listingCategory == ListingCategory.summerBridge)
            .length,
        3,
      );
      expect(
        catalog.openListings
            .where(
              (r) => r.listingCategory == ListingCategory.hourlyOrEngineering,
            )
            .length,
        4,
      );
      expect(catalog.roles.length, 28);
      final ids = catalog.roles.map((r) => r.id).toSet();
      expect(ids.length, 28);

      final slugPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
      for (final role in catalog.roles) {
        expect(slugPattern.hasMatch(role.id), isTrue, reason: role.id);
        expect(role.portals, isNotEmpty, reason: role.id);
        expect(role.salaryRange, isNotEmpty, reason: role.id);
        expect(role.workSetting, isNotEmpty, reason: role.id);
        expect(role.typicalSchedule, isNotEmpty, reason: role.id);
        expect(role.hiringWindow, isNotEmpty, reason: role.id);
        expect(role.keySkills.length, greaterThanOrEqualTo(3), reason: role.id);
        if (role.isOpenListing) {
          expect(role.applyDeadline, isNotEmpty, reason: role.id);
        }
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
        final count = catalog.sampleRoles.where((r) => r.track == track).length;
        expect(count, 2, reason: 'Track $track should seed 2 sample roles');
        expect(SeedCatalog.trackDefaults.containsKey(track), isTrue);
      }
    });

    test('seeds 12 target employers and 14 PII-free Action Plan items across all 4 phases', () {
      expect(catalog.targetEmployers.length, 12);
      for (final employer in catalog.targetEmployers) {
        final uri = Uri.tryParse(employer.boardUrl);
        expect(uri, isNotNull, reason: employer.boardUrl);
        expect(uri!.scheme == 'https' || uri.scheme == 'http', isTrue);
        expect(employer.boardUrl.contains('('), isFalse);
        expect(employer.boardUrl.contains(')'), isFalse);
      }

      expect(catalog.actionPlanItems.length, 14);
      final itemIds = <String>{};
      final subStepIds = <String>{};
      final slugPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
      for (final phase in ActionPhase.values) {
        expect(
          catalog.actionPlanItems.where((i) => i.phase == phase),
          isNotEmpty,
          reason: 'Phase $phase must have items',
        );
      }
      for (final item in catalog.actionPlanItems) {
        expect(slugPattern.hasMatch(item.id), isTrue, reason: item.id);
        expect(itemIds.add(item.id), isTrue, reason: 'Duplicate ${item.id}');
        expect(item.subSteps.length, greaterThanOrEqualTo(3), reason: item.id);
        for (final step in item.subSteps) {
          expect(slugPattern.hasMatch(step.id), isTrue, reason: step.id);
          expect(
            subStepIds.add(step.id),
            isTrue,
            reason: 'Duplicate sub-step ${step.id}',
          );
        }
        for (final link in item.links) {
          final uri = Uri.tryParse(link.url);
          expect(uri, isNotNull, reason: link.url);
          expect(uri!.scheme == 'https' || uri.scheme == 'http', isTrue);
          expect(link.url.contains('('), isFalse);
          expect(link.url.contains(')'), isFalse);
        }
      }
    });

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
        for (final item in catalog.actionPlanItems) ...<String>[
          item.title,
          item.summary,
          ...item.details,
          for (final step in item.subSteps) step.label,
          for (final tpl in item.templates) ...<String>[tpl.title, tpl.body],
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
