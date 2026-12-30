import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder/src/domain/models.dart';
import 'package:job_finder/src/domain/seed_catalog.dart';
import 'package:job_finder/src/domain/snapshot_codec.dart';
import 'package:job_finder/src/state/app_controller.dart';
import 'package:job_finder/src/storage/browser_actions.dart';
import 'package:job_finder/src/storage/local_state_store.dart';
import 'package:job_finder/src/storage/url_fragment_adapter.dart';
import 'package:job_finder/src/ui/app_shell.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> setViewport(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  group('JobFinderApp integration flows', () {
    testWidgets(
      'launches Role 1 on 375x812 mobile, rates 4 roles, and shows Clear Pattern in ProfileTab',
      (tester) async {
        await setViewport(tester, const Size(375, 812));
        final store = InMemoryStateStore();
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final browserActions = InMemoryBrowserActions();
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        await controller.initialize();
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await tester.pumpWidget(
          JobFinderApp(controller: controller, browserActions: browserActions),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationBar), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
        expect(
          find.text('Hardware Test or Calibration Engineer'),
          findsOneWidget,
        );

        for (var i = 0; i < 4; i++) {
          await controller.setVerdict(
            controller.allRoles[i].id,
            ReactionVerdict.wouldTry,
          );
        }
        await tester.pumpAndSettle();

        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Clear Pattern'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'uses NavigationRail at 1280x800 and supports Copy JSON -> Paste JSON email round-trip',
      (tester) async {
        await setViewport(tester, const Size(1280, 800));
        final store = InMemoryStateStore(
          initialState: UserState(
            reactions: const <String, RoleReaction>{
              'tektronix-hardware-test': RoleReaction(
                verdict: ReactionVerdict.wouldTry,
              ),
            },
          ),
        );
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final browserActions = InMemoryBrowserActions();
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        await controller.initialize();
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        String? copiedJson;
        await tester.pumpWidget(
          JobFinderApp(
            controller: controller,
            browserActions: browserActions,
            copyToClipboard: (text) async => copiedJson = text,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(NavigationRail), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);

        // Copy JSON via AppBar Share/Export button.
        await tester.tap(find.byTooltip('Share / Export'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Copy JSON'));
        await tester.pumpAndSettle();
        expect(copiedJson, isNotNull);
        expect(copiedJson, contains('tektronix-hardware-test'));

        // Close sheet and inspect the copied JSON via Paste JSON dialog.
        Navigator.of(tester.element(find.byType(AppShell))).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Paste JSON'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField).last, copiedJson!);
        await tester.tap(find.text('Inspect Snapshot'));
        await tester.pumpAndSettle();

        expect(controller.isViewingSnapshot, isTrue);
        expect(find.textContaining('Viewing shared snapshot'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'boots into SnapshotViewerMode from #s= hash without modifying local state',
      (tester) async {
        await setViewport(tester, const Size(375, 812));
        const codec = DefaultSnapshotCodec();
        final shared = UserState(
          reactions: const <String, RoleReaction>{
            'keysight-applications': RoleReaction(
              verdict: ReactionVerdict.wouldTry,
            ),
          },
        );
        final hash = (codec.encodeSnapshot(shared) as EncodeUrlOk).hashFragment;

        final store = InMemoryStateStore(
          initialState: UserState(
            reactions: const <String, RoleReaction>{
              'apple-hardware-validation': RoleReaction(
                verdict: ReactionVerdict.maybe,
              ),
            },
          ),
        );
        final urlAdapter = InMemoryUrlFragmentAdapter(hash);
        final browserActions = InMemoryBrowserActions();
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        await controller.initialize();
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await tester.pumpWidget(
          JobFinderApp(controller: controller, browserActions: browserActions),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('Viewing shared snapshot'), findsOneWidget);
        expect(
          controller.localState.reactions['apple-hardware-validation']?.verdict,
          ReactionVerdict.maybe,
        );
        expect(
          controller.localState.reactions['keysight-applications'],
          isNull,
        );
      },
    );

    testWidgets(
      'prompts on #b= bundle import and deduplicates repeated opens',
      (tester) async {
        await setViewport(tester, const Size(375, 812));
        const codec = DefaultSnapshotCodec();
        final bundle = RoleBundle(
          bundleTitle: 'Spring Optics Leads',
          roles: <RoleEntry>[
            RoleEntry(
              id: 'custom-thorlabs-optics',
              track: CareerTrackId.opticsPhotonics,
              title: 'Optical Engineer',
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
        final hash = (codec.encodeBundle(bundle) as EncodeUrlOk).hashFragment;

        final store = InMemoryStateStore();
        final urlAdapter = InMemoryUrlFragmentAdapter(hash);
        final browserActions = InMemoryBrowserActions();
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        await controller.initialize();
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await tester.pumpWidget(
          JobFinderApp(controller: controller, browserActions: browserActions),
        );
        await tester.pumpAndSettle();

        expect(find.text('Spring Optics Leads'), findsOneWidget);
        await tester.tap(find.text('Import Postings'));
        await tester.pumpAndSettle();
        expect(controller.localState.customRoles.length, 1);

        urlAdapter.emitFragment(hash);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Import Postings'));
        await tester.pumpAndSettle();
        expect(controller.localState.customRoles.length, 1);
      },
    );

    testWidgets(
      'displays recovery banners for LoadCorrupt and LoadUnsupportedVersion',
      (tester) async {
        await setViewport(tester, const Size(375, 812));
        final corruptStore = InMemoryStateStore(
          loadOverride: const LoadCorrupt(rawJson: '{bad'),
        );
        final urlAdapter1 = InMemoryUrlFragmentAdapter();
        final browserActions = InMemoryBrowserActions();
        final corruptController = AppController(
          store: corruptStore,
          urlFragmentAdapter: urlAdapter1,
        );
        await corruptController.initialize();
        addTearDown(() async {
          corruptController.dispose();
          await urlAdapter1.dispose();
        });

        await tester.pumpWidget(
          JobFinderApp(
            controller: corruptController,
            browserActions: browserActions,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Download Backup'), findsOneWidget);
        expect(find.text('Reset Fresh'), findsOneWidget);

        final futureStore = InMemoryStateStore(
          loadOverride: const LoadUnsupportedVersion(
            foundVersion: 2,
            rawJson: '{"sv":2}',
          ),
        );
        final urlAdapter2 = InMemoryUrlFragmentAdapter();
        final futureController = AppController(
          store: futureStore,
          urlFragmentAdapter: urlAdapter2,
        );
        await futureController.initialize();
        addTearDown(() async {
          futureController.dispose();
          await urlAdapter2.dispose();
        });

        await tester.pumpWidget(
          JobFinderApp(
            controller: futureController,
            browserActions: browserActions,
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Reload Latest App'), findsOneWidget);
        expect(find.text('Download Raw Backup'), findsOneWidget);
      },
    );

    testWidgets(
      'navigates to 4th Plan tab on mobile and desktop and toggles checklist progress',
      (tester) async {
        for (final size in const <Size>[Size(375, 812), Size(1280, 800)]) {
          await setViewport(tester, size);
          final store = InMemoryStateStore();
          final urlAdapter = InMemoryUrlFragmentAdapter();
          final browserActions = InMemoryBrowserActions();
          final controller = AppController(
            store: store,
            urlFragmentAdapter: urlAdapter,
          );
          await controller.initialize();
          addTearDown(() async {
            controller.dispose();
            await urlAdapter.dispose();
          });

          await tester.pumpWidget(
            JobFinderApp(
              controller: controller,
              browserActions: browserActions,
            ),
          );
          await tester.pumpAndSettle();

          await tester.tap(find.text('Plan'));
          await tester.pumpAndSettle();
          expect(find.text('Completed 0 of 14 items'), findsOneWidget);

          await tester.tap(
            find.byKey(const ValueKey<String>('action-checkbox-p1-lbnl-atlas')),
          );
          await tester.pumpAndSettle();
          expect(find.text('Completed 1 of 14 items'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
