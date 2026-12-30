import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder/src/state/app_controller.dart';
import 'package:job_finder/src/storage/local_state_store.dart';
import 'package:job_finder/src/storage/url_fragment_adapter.dart';
import 'package:job_finder/src/ui/plan_tab.dart';
import 'package:job_finder/src/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

Future<AppController> _createController({
  InMemoryStateStore? store,
  InMemoryUrlFragmentAdapter? urlAdapter,
}) async {
  final controller = AppController(
    store: store ?? InMemoryStateStore(),
    urlFragmentAdapter: urlAdapter ?? InMemoryUrlFragmentAdapter(),
  );
  await controller.initialize();
  return controller;
}

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: buildJobFinderTheme(),
    home: Scaffold(body: child),
  );
}

void main() {
  group('PlanTab', () {
    for (final viewport in const <Size>[Size(375, 812), Size(1280, 800)]) {
      testWidgets(
        'renders all 14 items and sprint filters without overflow at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (tester) async {
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final controller = await _createController();
          addTearDown(controller.dispose);

          await tester.pumpWidget(_wrap(PlanTab(controller: controller)));
          await tester.pumpAndSettle();

          expect(find.text('Completed 0 of 14 items'), findsOneWidget);
          expect(find.widgetWithText(ChoiceChip, 'All'), findsOneWidget);
          expect(find.widgetWithText(ChoiceChip, 'Sprint 1'), findsOneWidget);
          expect(
            find.widgetWithText(ChoiceChip, 'Spring 2027'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets(
      'transitions tristate checkbox Unchecked -> Partial -> Checked -> Unchecked, copies templates, and launches links',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final controller = await _createController();
        addTearDown(controller.dispose);

        final copied = <String>[];
        final launched = <Uri>[];

        await tester.pumpWidget(
          _wrap(
            PlanTab(
              controller: controller,
              copyToClipboard: (text) async => copied.add(text),
              launchExternalUrl: (uri) async {
                launched.add(uri);
                return true;
              },
            ),
          ),
        );
        await tester.pumpAndSettle();

        final parentBoxFinder = find.byKey(
          const ValueKey<String>('action-checkbox-p1-lbnl-atlas'),
        );
        expect(tester.widget<Checkbox>(parentBoxFinder).value, isFalse);

        // Expand p1-lbnl-atlas and check 1 sub-step -> Partial (null).
        await tester.tap(
          find.byKey(const ValueKey<String>('action-expand-p1-lbnl-atlas')),
        );
        await tester.pumpAndSettle();

        final subStepFinder = find.byKey(
          const ValueKey<String>('action-substep-p1-lbnl-atlas-1'),
        );
        await tester.ensureVisible(subStepFinder);
        await tester.tap(subStepFinder);
        await tester.pumpAndSettle();
        expect(tester.widget<Checkbox>(parentBoxFinder).value, isNull);
        expect(find.text('1/3'), findsOneWidget);

        // Tapping Partial parent checkbox advances to Checked (true), not Unchecked.
        await tester.ensureVisible(parentBoxFinder);
        await tester.tap(parentBoxFinder);
        await tester.pumpAndSettle();
        expect(tester.widget<Checkbox>(parentBoxFinder).value, isTrue);
        expect(find.text('Completed 1 of 14 items'), findsOneWidget);

        // Tapping Checked parent checkbox resets to Unchecked (false).
        await tester.tap(parentBoxFinder);
        await tester.pumpAndSettle();
        expect(tester.widget<Checkbox>(parentBoxFinder).value, isFalse);

        // Copy template and launch link.
        final copyBtn = find.text('Copy Template').first;
        await tester.ensureVisible(copyBtn);
        await tester.tap(copyBtn);
        await tester.pumpAndSettle();
        expect(copied, hasLength(1));
        expect(copied.first, contains('LBNL'));

        final linkChip = find.text('LBNL Job #7774');
        await tester.ensureVisible(linkChip);
        await tester.tap(linkChip);
        await tester.pumpAndSettle();
        expect(launched, hasLength(1));
        expect(
          launched.first.toString(),
          'https://jobs.lbl.gov/jobs/scientific-engineering-associate-7774',
        );

        // Enter private note and verify persistence.
        final noteFinder = find.byKey(
          const ValueKey<String>('action-note-p1-lbnl-atlas'),
        );
        await tester.ensureVisible(noteFinder);
        await tester.enterText(noteFinder, 'Asked advisor on Dec 29');
        await tester.pumpAndSettle();
        expect(
          controller.actionNoteFor('p1-lbnl-atlas'),
          'Asked advisor on Dec 29',
        );
      },
    );

    testWidgets(
      'shows SelectableText fallback on clipboard error and enforces read-only in snapshot mode',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final controller = await _createController();
        addTearDown(controller.dispose);

        controller.inspectPastedJson(controller.encodeCurrentJson());

        await tester.pumpWidget(
          _wrap(
            PlanTab(
              controller: controller,
              copyToClipboard: (_) =>
                  Future<void>.error(Exception('Clipboard blocked')),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Read-only mode'), findsOneWidget);
        final parentBox = tester.widget<Checkbox>(
          find.byKey(const ValueKey<String>('action-checkbox-p1-lbnl-atlas')),
        );
        expect(parentBox.onChanged, isNull);

        await tester.tap(
          find.byKey(const ValueKey<String>('action-expand-p1-lbnl-atlas')),
        );
        await tester.pumpAndSettle();

        final copyBtn = find.text('Copy Template').first;
        await tester.ensureVisible(copyBtn);
        await tester.tap(copyBtn);
        await tester.pumpAndSettle();
        expect(find.byType(SelectableText), findsOneWidget);
      },
    );
  });
}
