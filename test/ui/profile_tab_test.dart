import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder/src/domain/models.dart';
import 'package:job_finder/src/state/app_controller.dart';
import 'package:job_finder/src/storage/local_state_store.dart';
import 'package:job_finder/src/storage/url_fragment_adapter.dart';
import 'package:job_finder/src/ui/profile_tab.dart';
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

Widget _wrap(
  AppController controller, {
  VoidCallback? onOpenShare,
  VoidCallback? onOpenPasteJson,
}) {
  return MaterialApp(
    theme: buildJobFinderTheme(),
    home: Scaffold(
      body: ProfileTab(
        controller: controller,
        onOpenShare: onOpenShare ?? () {},
        onOpenPasteJson: onOpenPasteJson ?? () {},
      ),
    ),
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
  testWidgets('renders cleanly on mobile 375x812 with Early Signal badge', (
    tester,
  ) async {
    _setViewport(tester, const Size(375, 812));
    final controller = await _createController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(controller));
    await tester.pumpAndSettle();

    expect(find.text('Early Signal · Rate 4 more'), findsOneWidget);
    expect(find.text('Top Track Rankings'), findsOneWidget);
    expect(find.text('Five-Axis Preference Decoder'), findsOneWidget);
    expect(find.text('Guardrails & Dealbreakers'), findsOneWidget);
    expect(find.text('Resume Bullet Translator'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders cleanly on desktop 1280x800 with all five axes', (
    tester,
  ) async {
    _setViewport(tester, const Size(1280, 800));
    final controller = await _createController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(_wrap(controller));
    await tester.pumpAndSettle();

    for (final axis in PreferenceAxis.values) {
      expect(find.text(axis.title), findsOneWidget);
      expect(find.text(axis.lowPoleLabel), findsOneWidget);
      expect(find.text(axis.highPoleLabel), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'transitions to Clear Pattern after 4 ratings and renders Guardrails card',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      final roles = controller.allRoles;
      await controller.setVerdict(roles[0].id, ReactionVerdict.wouldTry);
      await controller.setVerdict(roles[1].id, ReactionVerdict.hardNo);
      await controller.toggleRejectionReason(
        roles[1].id,
        RejectionReason.hoursIntensity,
      );
      await controller.setVerdict(roles[2].id, ReactionVerdict.maybe);
      await controller.setVerdict(roles[3].id, ReactionVerdict.wouldTry);

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      expect(find.text('Clear Pattern'), findsOneWidget);
      expect(find.text(RejectionReason.hoursIntensity.label), findsOneWidget);
      expect(
        find.text('${roles[1].title} (${roles[1].company})'),
        findsOneWidget,
      );
    },
  );

  testWidgets('invokes onOpenShare and onOpenPasteJson callbacks', (
    tester,
  ) async {
    _setViewport(tester, const Size(1280, 800));
    final controller = await _createController();
    addTearDown(controller.dispose);

    var shareTapped = 0;
    var pasteTapped = 0;

    await tester.pumpWidget(
      _wrap(
        controller,
        onOpenShare: () => shareTapped++,
        onOpenPasteJson: () => pasteTapped++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Share / Export'));
    await tester.tap(find.text('Paste JSON'));
    await tester.pumpAndSettle();

    expect(shareTapped, 1);
    expect(pasteTapped, 1);
  });

  testWidgets(
    'supports local resume bullet editing, clipboard copy, and alumni prompts',
    (tester) async {
      _setViewport(tester, const Size(1280, 800));
      final controller = await _createController();
      addTearDown(controller.dispose);

      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              final args = call.arguments as Map<dynamic, dynamic>;
              copiedText = args['text'] as String?;
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      await tester.pumpWidget(_wrap(controller));
      await tester.pumpAndSettle();

      final firstTemplate = controller.catalog.resumeTemplates.first;
      final textField = find.byType(TextField);
      await tester.ensureVisible(textField);
      await tester.enterText(textField, 'Custom edited lab automation bullet.');
      await tester.pumpAndSettle();

      expect(
        controller.resumeTextFor(firstTemplate),
        'Custom edited lab automation bullet.',
      );

      final copyButton = find.text('Copy Bullet');
      await tester.ensureVisible(copyButton);
      await tester.tap(copyButton);
      await tester.pumpAndSettle();

      expect(copiedText, 'Custom edited lab automation bullet.');
      expect(
        find.text(controller.catalog.alumniChatPrompts.first),
        findsOneWidget,
      );
    },
  );

  testWidgets('falls back to SelectableText dialog when clipboard throws', (
    tester,
  ) async {
    _setViewport(tester, const Size(1280, 800));
    final controller = await _createController();
    addTearDown(controller.dispose);

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            throw PlatformException(code: 'CLIPBOARD_DENIED');
          }
          return null;
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    await tester.pumpWidget(_wrap(controller));
    await tester.pumpAndSettle();

    final copyButton = find.text('Copy Bullet');
    await tester.ensureVisible(copyButton);
    await tester.tap(copyButton);
    await tester.pumpAndSettle();

    expect(find.text('Copy Resume Bullet'), findsOneWidget);
    expect(find.byType(SelectableText), findsOneWidget);
  });
}
