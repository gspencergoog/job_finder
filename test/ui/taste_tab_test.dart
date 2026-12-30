import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder/src/domain/models.dart';
import 'package:job_finder/src/state/app_controller.dart';
import 'package:job_finder/src/storage/local_state_store.dart';
import 'package:job_finder/src/storage/url_fragment_adapter.dart';
import 'package:job_finder/src/ui/taste_tab.dart';
import 'package:job_finder/src/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

Future<AppController> _createController({UserState? initialState}) async {
  final controller = AppController(
    store: InMemoryStateStore(initialState: initialState),
    urlFragmentAdapter: InMemoryUrlFragmentAdapter(),
  );
  await controller.initialize();
  return controller;
}

Widget _wrap(AppController controller) {
  return MaterialApp(
    theme: buildJobFinderTheme(),
    home: Scaffold(body: TasteTab(controller: controller)),
  );
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  testWidgets('renders cleanly on mobile 375x812 with zero overflow', (
    tester,
  ) async {
    _setViewport(tester, const Size(375, 812));
    final controller = await _createController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(controller));
    await tester.pumpAndSettle();

    expect(find.text('0 of 28 rated'), findsOneWidget);
    expect(find.text('Role 1 of 28'), findsOneWidget);
    expect(find.text('Sample Role · Watch'), findsOneWidget);
    expect(
      find.text('Tap any bullet: + sounds good, - no thanks'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders cleanly on desktop 1280x800 with zero overflow', (
    tester,
  ) async {
    _setViewport(tester, const Size(1280, 800));
    final controller = await _createController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(controller));
    await tester.pumpAndSettle();

    expect(find.text('Hardware Test or Calibration Engineer'), findsOneWidget);
    expect(find.text('Est. Base Pay'), findsOneWidget);
    expect(find.text(r'$76k–$92k/yr (est.)'), findsOneWidget);
    expect(find.text('On-site hardware lab'), findsOneWidget);
    expect(find.text('Standard ~40 hrs/wk'), findsOneWidget);
    expect(find.text('PyVISA'), findsOneWidget);
    expect(find.text('Typical Tuesday'), findsOneWidget);
    expect(find.text('Why You Fit'), findsOneWidget);
    expect(find.text('Honest Tradeoff'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'tri-state statement chip cycling updates sentiment & semantics',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      final role = controller.allRoles.first;
      final statement = role.statements.first;
      final chipFinder = find.text(statement.text);

      expect(
        find.bySemanticsLabel('${statement.text} (Neutral)'),
        findsOneWidget,
      );

      await tester.tap(chipFinder);
      await tester.pumpAndSettle();
      expect(
        controller.reactionFor(role.id).chips[statement.id],
        ChipSentiment.liked,
      );
      expect(
        find.bySemanticsLabel('${statement.text} (Sounds good)'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);

      await tester.tap(chipFinder);
      await tester.pumpAndSettle();
      expect(
        controller.reactionFor(role.id).chips[statement.id],
        ChipSentiment.disliked,
      );
      expect(
        find.bySemanticsLabel('${statement.text} (No thanks)'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.remove_circle_outline), findsOneWidget);

      await tester.tap(chipFinder);
      await tester.pumpAndSettle();
      expect(
        controller.reactionFor(role.id).chips.containsKey(statement.id),
        isFalse,
      );
      expect(
        find.bySemanticsLabel('${statement.text} (Neutral)'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Maybe and Hard no do not auto-advance and reveal RejectionReason tray',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      final firstRole = controller.allRoles.first;
      expect(find.text(RejectionReason.hoursIntensity.label), findsNothing);

      final maybeButton = find.widgetWithText(OutlinedButton, 'Maybe');
      await tester.ensureVisible(maybeButton);
      await tester.tap(maybeButton);
      await tester.pumpAndSettle();

      expect(controller.currentDeckIndex, 0);
      expect(
        controller.reactionFor(firstRole.id).verdict,
        ReactionVerdict.maybe,
      );
      expect(find.text('Role 1 of 28'), findsOneWidget);
      expect(find.text(RejectionReason.hoursIntensity.label), findsOneWidget);

      final hoursChip = find.widgetWithText(
        FilterChip,
        RejectionReason.hoursIntensity.label,
      );
      await tester.ensureVisible(hoursChip);
      await tester.tap(hoursChip);
      await tester.pumpAndSettle();

      expect(
        controller.reactionFor(firstRole.id).reasons,
        contains(RejectionReason.hoursIntensity),
      );

      final hardNoButton = find.widgetWithText(OutlinedButton, 'Hard no');
      await tester.ensureVisible(hardNoButton);
      await tester.tap(hardNoButton);
      await tester.pumpAndSettle();

      expect(controller.currentDeckIndex, 0);
      expect(
        controller.reactionFor(firstRole.id).verdict,
        ReactionVerdict.hardNo,
      );
      expect(find.text('Why Hard no? (optional)'), findsOneWidget);
    },
  );

  testWidgets('Previous/Next navigation and Undo snackbar work as expected', (
    tester,
  ) async {
    _setViewport(tester, const Size(1280, 800));
    final controller = await _createController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(controller));
    await tester.pumpAndSettle();

    final firstRole = controller.allRoles.first;
    final wouldTryButton = find.widgetWithText(OutlinedButton, 'Would try');
    await tester.ensureVisible(wouldTryButton);
    await tester.tap(wouldTryButton);
    await tester.pumpAndSettle();

    expect(
      controller.reactionFor(firstRole.id).verdict,
      ReactionVerdict.wouldTry,
    );
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(
      controller.reactionFor(firstRole.id).verdict,
      ReactionVerdict.unrated,
    );

    final nextButton = find.text('Next');
    await tester.ensureVisible(nextButton);
    await tester.tap(nextButton);
    await tester.pumpAndSettle();
    expect(controller.currentDeckIndex, 1);
    expect(find.text('Role 2 of 28'), findsOneWidget);

    final previousButton = find.text('Previous');
    await tester.ensureVisible(previousButton);
    await tester.tap(previousButton);
    await tester.pumpAndSettle();
    expect(controller.currentDeckIndex, 0);
    expect(find.text('Role 1 of 28'), findsOneWidget);
  });

  testWidgets('Track Explorer filters roles and jumps back to Deck on tap', (
    tester,
  ) async {
    _setViewport(tester, const Size(1280, 800));
    final controller = await _createController();
    addTearDown(controller.dispose);

    await controller.setVerdict(
      controller.allRoles.first.id,
      ReactionVerdict.wouldTry,
    );

    await tester.pumpWidget(_wrap(controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tracks'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ChoiceChip, 'All'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Salaried Physics'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'All Open Now'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Hourly / Eng'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'West Coast'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Commercial Only'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Unrated'), findsOneWidget);
    expect(find.text('New Graduate Test Engineer'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Salaried Physics'));
    await tester.pumpAndSettle();
    expect(
      find.text('Scientific Engineering Associate (Physics Division, ATLAS)'),
      findsOneWidget,
    );
    expect(
      find.text('Semiconductor Field Service Engineer (New College Grad)'),
      findsNothing,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'All Open Now'));
    await tester.pumpAndSettle();
    expect(find.text('Salaried Full-Time Physics-Major Roles'), findsOneWidget);
    expect(find.text('Hourly & Aerospace Engineering Options'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Commercial Only'));
    await tester.pumpAndSettle();
    expect(find.text('New Graduate Test Engineer'), findsNothing);
    expect(find.text('Hardware Test or Calibration Engineer'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Unrated'));
    await tester.pumpAndSettle();
    expect(find.text('Hardware Test or Calibration Engineer'), findsNothing);
    expect(find.text('Camera or Hardware Validation Engineer'), findsOneWidget);

    await tester.tap(find.text('Camera or Hardware Validation Engineer'));
    await tester.pumpAndSettle();

    expect(controller.currentDeckIndex, 1);
    expect(find.text('Role 2 of 28'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tap hint banner dismisses and snapshot mode is read-only', (
    tester,
  ) async {
    _setViewport(tester, const Size(1280, 800));
    final controller = await _createController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(controller));
    await tester.pumpAndSettle();

    expect(
      find.text('Tap any bullet: + sounds good, - no thanks'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Dismiss hint'));
    await tester.pumpAndSettle();
    expect(
      find.text('Tap any bullet: + sounds good, - no thanks'),
      findsNothing,
    );

    final jsonPayload = controller.encodeCurrentJson();
    controller.inspectPastedJson(jsonPayload);
    await tester.pumpAndSettle();

    final role = controller.allRoles.first;
    final statement = role.statements.first;
    await tester.tap(find.text(statement.text));
    await tester.pumpAndSettle();
    expect(controller.reactionFor(role.id).chips, isEmpty);
  });
}
