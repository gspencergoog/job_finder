import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder/src/domain/models.dart';
import 'package:job_finder/src/domain/snapshot_codec.dart';
import 'package:job_finder/src/state/app_controller.dart';
import 'package:job_finder/src/storage/browser_actions.dart';
import 'package:job_finder/src/storage/local_state_store.dart';
import 'package:job_finder/src/storage/url_fragment_adapter.dart';
import 'package:job_finder/src/ui/share_sheets.dart';
import 'package:job_finder/src/ui/theme.dart';
import 'package:material_ui/material_ui.dart';

class _OverflowSnapshotCodec extends DefaultSnapshotCodec {
  const _OverflowSnapshotCodec();

  @override
  EncodeResult encodeSnapshot(
    UserState state, {
    bool includeResumeEdits = false,
  }) {
    return EncodeOverflowToJson(
      jsonFallback: encodeJson(state, includeResumeEdits: includeResumeEdits),
      encodedChars: 2450,
    );
  }
}

Future<AppController> _createController({
  InMemoryStateStore? store,
  InMemoryUrlFragmentAdapter? urlAdapter,
  SnapshotCodec codec = const DefaultSnapshotCodec(),
}) async {
  final controller = AppController(
    store: store ?? InMemoryStateStore(),
    urlFragmentAdapter: urlAdapter ?? InMemoryUrlFragmentAdapter(),
    codec: codec,
  );
  await controller.initialize();
  return controller;
}

Widget _wrapTestScaffold({required Widget body}) {
  return MaterialApp(
    theme: buildJobFinderTheme(),
    home: Scaffold(body: body),
  );
}

void main() {
  group('share_sheets', () {
    for (final viewport in const <Size>[Size(375, 812), Size(1280, 800)]) {
      testWidgets(
        'renders ShareExportSheet and banners without overflow at ${viewport.width.toInt()}x${viewport.height.toInt()}',
        (tester) async {
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          const badJson = '{corrupt';
          final store = InMemoryStateStore(
            loadOverride: const LoadCorrupt(rawJson: badJson),
          );
          final urlAdapter = InMemoryUrlFragmentAdapter();
          final controller = await _createController(
            store: store,
            urlAdapter: urlAdapter,
          );
          addTearDown(() async {
            controller.dispose();
            await urlAdapter.dispose();
          });

          final browserActions = InMemoryBrowserActions();
          final snapshotJson = controller.encodeCurrentJson();
          controller.inspectPastedJson(snapshotJson);

          await tester.pumpWidget(
            _wrapTestScaffold(
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  StorageHealthBanner(
                    controller: controller,
                    browserActions: browserActions,
                  ),
                  SnapshotViewerBanner(controller: controller),
                  Builder(
                    builder: (context) => ElevatedButton(
                      onPressed: () => showShareExportSheet(
                        context,
                        controller: controller,
                        browserActions: browserActions,
                        copyToClipboard: (_) async {},
                      ),
                      child: const Text('Open Share'),
                    ),
                  ),
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.text('Open Share'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text('Share & Export Snapshot'), findsOneWidget);
        },
      );
    }

    testWidgets(
      'Copy JSON omits resumeEdits by default and includes them when opted in',
      (tester) async {
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createController(urlAdapter: urlAdapter);
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await controller.setResumeEdit('hardware-test', 'Custom resume line');
        await controller.toggleActionItem('p1-suli');
        await controller.setActionNote('p1-suli', 'Private advisor note');
        final copiedTexts = <String>[];
        final browserActions = InMemoryBrowserActions();

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showShareExportSheet(
                  context,
                  controller: controller,
                  browserActions: browserActions,
                  copyToClipboard: (text) async => copiedTexts.add(text),
                ),
                child: const Text('Share'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Share'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Copy JSON'));
        await tester.pumpAndSettle();
        expect(copiedTexts, hasLength(1));
        expect(copiedTexts.first.contains('"ac"'), isTrue);
        expect(copiedTexts.first.contains('"rm"'), isFalse);
        expect(copiedTexts.first.contains('"an"'), isFalse);

        await tester.tap(
          find.text('Include local resume and action-plan notes'),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Copy JSON'));
        await tester.pumpAndSettle();
        expect(copiedTexts, hasLength(2));
        expect(copiedTexts.last.contains('"rm"'), isTrue);
        expect(copiedTexts.last.contains('"an"'), isTrue);
        expect(copiedTexts.last.contains('Custom resume line'), isTrue);
        expect(copiedTexts.last.contains('Private advisor note'), isTrue);
      },
    );

    testWidgets(
      'shows SelectableText fallback when copyToClipboard throws, and records Download .json',
      (tester) async {
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createController(urlAdapter: urlAdapter);
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await controller.setResumeEdit('hardware-test', 'Local edit');
        final browserActions = InMemoryBrowserActions();

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showShareExportSheet(
                  context,
                  controller: controller,
                  browserActions: browserActions,
                  copyToClipboard: (_) =>
                      Future<void>.error(Exception('Clipboard blocked')),
                ),
                child: const Text('Share'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Share'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Copy Readable Summary'));
        await tester.pumpAndSettle();

        expect(find.byType(SelectableText), findsOneWidget);
        await tester.tap(find.text('Close').last);
        await tester.pumpAndSettle();

        await tester.tap(find.text('Download .json'));
        await tester.pumpAndSettle();

        expect(browserActions.downloads, hasLength(1));
        expect(
          browserActions.downloads.first.filename,
          'physics-job-explorer-backup.json',
        );
        expect(
          browserActions.downloads.first.content.contains('Local edit'),
          isTrue,
        );
      },
    );

    testWidgets(
      'shows EncodeOverflowToJson warning when snapshot exceeds 2,000 chars and exports #b= custom bundle',
      (tester) async {
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createController(
          urlAdapter: urlAdapter,
          codec: const _OverflowSnapshotCodec(),
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await controller.addCustomRole(
          title: 'Optics Test Engineer',
          company: 'Photonics Inc',
          location: 'San Jose, CA',
          track: CareerTrackId.opticsPhotonics,
          isWestCoast: true,
          isDefenseOrClearance: false,
        );

        final copiedTexts = <String>[];
        final browserActions = InMemoryBrowserActions();

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showShareExportSheet(
                  context,
                  controller: controller,
                  browserActions: browserActions,
                  copyToClipboard: (text) async => copiedTexts.add(text),
                ),
                child: const Text('Share'),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Share'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Copy Share Link'));
        await tester.pumpAndSettle();

        expect(
          find.text(
            'Snapshot is 2450 chars (over 2,000-char URL limit). Use Copy JSON or Download .json instead.',
          ),
          findsOneWidget,
        );

        final exportBundleFinder = find.text('Export Custom Role Bundle (#b=)');
        await tester.ensureVisible(exportBundleFinder);
        await tester.tap(exportBundleFinder);
        await tester.pumpAndSettle();

        expect(copiedTexts, hasLength(1));
        expect(copiedTexts.first, contains('#b='));
      },
    );

    testWidgets(
      'Paste JSON dialog shows inline error on invalid JSON and opens SnapshotViewerMode on valid JSON without mutating localState',
      (tester) async {
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = await _createController(urlAdapter: urlAdapter);
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        final sharedState = UserState(
          reactions: const <String, RoleReaction>{
            'tektronix-hardware-test': RoleReaction(
              verdict: ReactionVerdict.wouldTry,
            ),
          },
        );
        final sharedJson = const DefaultSnapshotCodec().encodeJson(sharedState);

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: Column(
              children: <Widget>[
                SnapshotViewerBanner(controller: controller),
                Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () =>
                        showPasteJsonDialog(context, controller: controller),
                    child: const Text('Paste JSON'),
                  ),
                ),
              ],
            ),
          ),
        );

        await tester.tap(find.text('Paste JSON'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField), '{not valid json');
        await tester.tap(find.text('Inspect Snapshot'));
        await tester.pumpAndSettle();

        // Dialog stays open with inline error.
        expect(find.text('Inspect Snapshot'), findsOneWidget);
        expect(controller.isViewingSnapshot, isFalse);

        // Valid JSON closes dialog and opens SnapshotViewerBanner without touching localState.
        await tester.enterText(find.byType(TextField), sharedJson);
        await tester.tap(find.text('Inspect Snapshot'));
        await tester.pumpAndSettle();

        expect(find.text('Inspect Snapshot'), findsNothing);
        expect(controller.isViewingSnapshot, isTrue);
        expect(controller.localState.reactions, isEmpty);
        expect(
          find.text('Viewing shared snapshot — your local state is untouched'),
          findsOneWidget,
        );

        // Close leaves local state empty; Import commits it.
        await tester.tap(find.text('Close'));
        await tester.pumpAndSettle();
        expect(controller.isViewingSnapshot, isFalse);
        expect(controller.localState.reactions, isEmpty);

        controller.inspectPastedJson(sharedJson);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Import into This Browser'));
        await tester.pumpAndSettle();
        expect(controller.isViewingSnapshot, isFalse);
        expect(
          controller.localState.reactions['tektronix-hardware-test']?.verdict,
          ReactionVerdict.wouldTry,
        );
      },
    );

    testWidgets('BundleImportDialog displays bundle title and imports roles', (
      tester,
    ) async {
      final bundle = const RoleBundle(
        bundleTitle: 'Spring Optics Batch',
        roles: <RoleEntry>[
          RoleEntry(
            id: 'custom-optics-batch-1',
            track: CareerTrackId.opticsPhotonics,
            title: 'Photonics Lab Engineer',
            company: 'OptiCorp',
            location: 'San Diego, CA',
            isWestCoast: true,
            isDefenseOrClearance: false,
            portals: <RolePortal>[],
            axisPositions: <PreferenceAxis, double>{},
            statements: <StatementItem>[],
            isCustom: true,
          ),
        ],
      );
      final encodedBundle = (const DefaultSnapshotCodec().encodeBundle(
        bundle,
      ) as EncodeUrlOk).hashFragment;
      final urlAdapter = InMemoryUrlFragmentAdapter(encodedBundle);
      final controller = await _createController(urlAdapter: urlAdapter);
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });

      await tester.pumpWidget(
        _wrapTestScaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () =>
                  showBundleImportDialog(context, controller: controller),
              child: const Text('Review Bundle'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Review Bundle'));
      await tester.pumpAndSettle();

      expect(find.text('Spring Optics Batch'), findsOneWidget);
      expect(
        find.text('1 role posting ready to import into your custom roles.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Import Postings'));
      await tester.pumpAndSettle();

      expect(controller.localState.customRoles, hasLength(1));
      expect(
        controller.localState.customRoles.first.title,
        'Photonics Lab Engineer',
      );
    });

    testWidgets(
      'StorageHealthBanner handles corruptBackupReady, unsupportedFutureVersion, and memoryFallback',
      (tester) async {
        // 1. corruptBackupReady
        final corruptStore = InMemoryStateStore(
          loadOverride: const LoadCorrupt(rawJson: '{bad'),
        );
        final url1 = InMemoryUrlFragmentAdapter();
        final c1 = await _createController(
          store: corruptStore,
          urlAdapter: url1,
        );
        addTearDown(() async {
          c1.dispose();
          await url1.dispose();
        });
        final actions1 = InMemoryBrowserActions();

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: StorageHealthBanner(controller: c1, browserActions: actions1),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Download Backup'));
        await tester.pumpAndSettle();
        expect(actions1.downloads.single.filename, 'corrupt-backup.json');
        expect(actions1.downloads.single.content, '{bad');

        await tester.tap(find.text('Reset Fresh'));
        await tester.pumpAndSettle();
        expect(c1.storageHealth, StorageHealth.normal);

        // 2. unsupportedFutureVersion
        final futureStore = InMemoryStateStore(
          loadOverride: const LoadUnsupportedVersion(
            foundVersion: 9,
            rawJson: '{"sv":9}',
          ),
        );
        final url2 = InMemoryUrlFragmentAdapter();
        final c2 = await _createController(
          store: futureStore,
          urlAdapter: url2,
        );
        addTearDown(() async {
          c2.dispose();
          await url2.dispose();
        });
        final actions2 = InMemoryBrowserActions();

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: StorageHealthBanner(controller: c2, browserActions: actions2),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('v9'), findsOneWidget);
        await tester.tap(find.text('Reload Latest App'));
        await tester.pumpAndSettle();
        expect(actions2.reloadCount, 1);

        await tester.tap(find.text('Download Raw Backup'));
        await tester.pumpAndSettle();
        expect(actions2.downloads.single.content, '{"sv":9}');

        // 3. memoryFallback
        final memoryStore = InMemoryStateStore(
          loadOverride: const LoadUnavailable('Quota blocked'),
        );
        final url3 = InMemoryUrlFragmentAdapter();
        final c3 = await _createController(
          store: memoryStore,
          urlAdapter: url3,
        );
        addTearDown(() async {
          c3.dispose();
          await url3.dispose();
        });
        final actions3 = InMemoryBrowserActions();

        await tester.pumpWidget(
          _wrapTestScaffold(
            body: StorageHealthBanner(controller: c3, browserActions: actions3),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('in memory'), findsOneWidget);
        await tester.tap(find.text('Download Backup'));
        await tester.pumpAndSettle();
        expect(
          actions3.downloads.single.filename,
          'physics-job-explorer-backup.json',
        );
      },
    );
  });
}
