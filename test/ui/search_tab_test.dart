import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder/src/domain/models.dart';
import 'package:job_finder/src/state/app_controller.dart';
import 'package:job_finder/src/storage/local_state_store.dart';
import 'package:job_finder/src/storage/url_fragment_adapter.dart';
import 'package:job_finder/src/ui/search_tab.dart';
import 'package:job_finder/src/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

Future<AppController> _createInitializedController({
  InMemoryStateStore? store,
  InMemoryUrlFragmentAdapter? urlAdapter,
}) async {
  final actualStore = store ?? InMemoryStateStore();
  final actualUrl = urlAdapter ?? InMemoryUrlFragmentAdapter();
  final controller = AppController(
    store: actualStore,
    urlFragmentAdapter: actualUrl,
  );
  await controller.initialize();
  return controller;
}

Widget _wrapWithApp(Widget child) {
  return MaterialApp(
    theme: buildJobFinderTheme(),
    home: Scaffold(body: child),
  );
}

void main() {
  group('SearchTab', () {
    for (final viewport in const <Size>[Size(375, 812), Size(1280, 800)]) {
      testWidgets(
        'renders all hubs, search resources, and milestones without overflow at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (tester) async {
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final urlAdapter = InMemoryUrlFragmentAdapter();
          final controller = await _createInitializedController(
            urlAdapter: urlAdapter,
          );
          addTearDown(() async {
            controller.dispose();
            await urlAdapter.dispose();
          });

          await tester.pumpWidget(
            _wrapWithApp(SearchTab(controller: controller)),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('Custom Posting Intake'), findsOneWidget);
          expect(find.text('Target Employers to Watch'), findsOneWidget);
          expect(find.text('Smart Board & Query Launcher'), findsOneWidget);
          expect(find.text('Employer Directories'), findsOneWidget);
          expect(find.text('Niche Job Boards'), findsOneWidget);
          expect(find.text('Smart Boolean Queries'), findsOneWidget);
          expect(find.text('Geographic Hubs Directory'), findsOneWidget);
          expect(find.text('Hiring-Wave Calendar'), findsOneWidget);

          for (final hub in controller.catalog.geographicHubs) {
            expect(find.text(hub.name), findsOneWidget);
          }
          for (final resource in controller.catalog.searchResources) {
            expect(find.text(resource.title), findsOneWidget);
          }
          for (final milestone in controller.catalog.hiringMilestones) {
            expect(find.text(milestone.timeframe), findsOneWidget);
          }
        },
      );
    }

    testWidgets(
      'filters geographic hubs between All, West Coast, and National',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createInitializedController(
          urlAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await tester.pumpWidget(
          _wrapWithApp(SearchTab(controller: controller)),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(
          find.widgetWithText(ChoiceChip, 'West Coast'),
        );
        await tester.tap(find.widgetWithText(ChoiceChip, 'West Coast'));
        await tester.pumpAndSettle();

        expect(find.text('Bay Area & Silicon Valley'), findsOneWidget);
        expect(find.text('Denver & Boulder'), findsNothing);

        await tester.tap(find.widgetWithText(ChoiceChip, 'National'));
        await tester.pumpAndSettle();

        expect(find.text('Bay Area & Silicon Valley'), findsNothing);
        expect(find.text('Denver & Boulder'), findsOneWidget);
        expect(find.text('Washington, D.C. Metro'), findsOneWidget);
      },
    );

    testWidgets(
      'validates custom role form (required fields, javascript: rejection, length caps) and saves valid role',
      (tester) async {
        tester.view.physicalSize = const Size(375, 812);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createInitializedController(
          urlAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await tester.pumpWidget(
          _wrapWithApp(SearchTab(controller: controller)),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Add Custom Role'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Submit empty form -> required field errors.
        await tester.tap(find.text('Save Role'));
        await tester.pumpAndSettle();
        expect(find.text('Role title is required.'), findsOneWidget);
        expect(find.text('Company is required.'), findsOneWidget);

        // Exceed length caps and pass javascript: URL.
        await tester.ensureVisible(find.text('Role Title *'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Role Title *'),
          'A' * 121,
        );
        await tester.ensureVisible(find.text('Company *'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Company *'),
          'B' * 81,
        );
        await tester.ensureVisible(find.text('Location'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Location'),
          'C' * 81,
        );
        await tester.ensureVisible(find.text('Posting URL (optional)'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Posting URL (optional)'),
          'javascript:alert(1)',
        );
        await tester.ensureVisible(find.text('Duty Bullet 1'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Duty Bullet 1'),
          'D' * 181,
        );
        await tester.ensureVisible(find.text('Honest Tradeoff (optional)'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Honest Tradeoff (optional)'),
          'E' * 181,
        );

        await tester.tap(find.text('Save Role'));
        await tester.pumpAndSettle();

        expect(
          find.text('Role title must be 120 characters or fewer.'),
          findsOneWidget,
        );
        expect(
          find.text('Company must be 80 characters or fewer.'),
          findsOneWidget,
        );
        expect(
          find.text('Location must be 80 characters or fewer.'),
          findsOneWidget,
        );
        expect(
          find.text('Enter a valid http:// or https:// URL.'),
          findsOneWidget,
        );
        expect(
          find.text('Duty bullet must be 180 characters or fewer.'),
          findsOneWidget,
        );
        expect(
          find.text('Tradeoff bullet must be 180 characters or fewer.'),
          findsOneWidget,
        );
        expect(controller.activeState.customRoles, isEmpty);

        // Enter valid role fields.
        await tester.ensureVisible(find.text('Role Title *'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Role Title *'),
          'Laser Integration Engineer',
        );
        await tester.ensureVisible(find.text('Company *'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Company *'),
          'Coherent',
        );
        await tester.ensureVisible(find.text('Location'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Location'),
          'Santa Clara, CA',
        );
        await tester.ensureVisible(find.text('Estimated Salary (optional)'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Estimated Salary (optional)'),
          r'$82k-$98k/yr (est.)',
        );
        await tester.ensureVisible(find.text('Posting URL (optional)'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Posting URL (optional)'),
          'https://jobs.example.com/laser-test',
        );
        await tester.ensureVisible(find.text('Duty Bullet 1'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Duty Bullet 1'),
          'Align fiber-coupled diode lasers on optical benches.',
        );
        await tester.ensureVisible(find.text('Honest Tradeoff (optional)'));
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Honest Tradeoff (optional)'),
          'Cleanroom gowning required daily.',
        );

        await tester.ensureVisible(
          find.byType(DropdownButtonFormField<CareerTrackId>),
        );
        await tester.tap(find.byType(DropdownButtonFormField<CareerTrackId>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Optics, Lasers & Photonics').last);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('West Coast location'));
        await tester.tap(find.text('West Coast location'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Save Role'));
        await tester.pumpAndSettle();

        expect(controller.activeState.customRoles, hasLength(1));
        final saved = controller.activeState.customRoles.first;
        expect(saved.title, 'Laser Integration Engineer');
        expect(saved.company, 'Coherent');
        expect(saved.track, CareerTrackId.opticsPhotonics);
        expect(saved.isWestCoast, isTrue);
        expect(saved.salaryRange, r'$82k-$98k/yr (est.)');
        expect(saved.portals.first.url, 'https://jobs.example.com/laser-test');
        expect(find.text(r'$82k-$98k/yr (est.)'), findsOneWidget);
        expect(
          find.text('Laser Integration Engineer — Coherent'),
          findsOneWidget,
        );
      },
    );

    testWidgets('disables Add Custom Role while viewing a shared snapshot', (
      tester,
    ) async {
      final urlAdapter = InMemoryUrlFragmentAdapter();
      final controller = await _createInitializedController(
        urlAdapter: urlAdapter,
      );
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });

      final json = controller.encodeCurrentJson();
      controller.inspectPastedJson(json);

      await tester.pumpWidget(_wrapWithApp(SearchTab(controller: controller)));
      await tester.pumpAndSettle();

      final buttonFinder = find.widgetWithText(FilledButton, 'Add Custom Role');
      final button = tester.widget<FilledButton>(buttonFinder);
      expect(button.onPressed, isNull);
    });

    testWidgets('invokes onOpenPlan when tapping Open Action Plan button', (
      tester,
    ) async {
      final urlAdapter = InMemoryUrlFragmentAdapter();
      final controller = await _createInitializedController(
        urlAdapter: urlAdapter,
      );
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });

      var openedPlan = false;
      await tester.pumpWidget(
        _wrapWithApp(
          SearchTab(
            controller: controller,
            onOpenPlan: () => openedPlan = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final openPlanFinder = find.text('Open Action Plan');
      await tester.ensureVisible(openPlanFinder);
      await tester.tap(openPlanFinder);
      await tester.pumpAndSettle();
      expect(openedPlan, isTrue);
    });
  });
}
