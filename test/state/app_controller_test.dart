import 'package:flutter_test/flutter_test.dart';
import 'package:job_finder/src/domain/models.dart';
import 'package:job_finder/src/domain/snapshot_codec.dart';
import 'package:job_finder/src/state/app_controller.dart';
import 'package:job_finder/src/storage/local_state_store.dart';
import 'package:job_finder/src/storage/url_fragment_adapter.dart';

void main() {
  group('AppController', () {
    test(
      'boots into Role 1 and supports verdict, chip cycling, reasons, and undo',
      () async {
        final store = InMemoryStateStore();
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await controller.initialize();
        expect(controller.currentDeckIndex, 0);
        expect(controller.storageHealth, StorageHealth.normal);

        final roleId = controller.allRoles.first.id;
        final stmtId = controller.allRoles.first.statements.first.id;

        await controller.cycleStatementChip(roleId, stmtId);
        expect(
          controller.reactionFor(roleId).chips[stmtId],
          ChipSentiment.liked,
        );

        await controller.cycleStatementChip(roleId, stmtId);
        expect(
          controller.reactionFor(roleId).chips[stmtId],
          ChipSentiment.disliked,
        );

        await controller.setVerdict(roleId, ReactionVerdict.hardNo);
        await controller.toggleRejectionReason(
          roleId,
          RejectionReason.hoursIntensity,
        );
        expect(controller.canUndo, isTrue);
        expect(controller.reactionFor(roleId).verdict, ReactionVerdict.hardNo);
        expect(
          controller.reactionFor(roleId).reasons,
          contains(RejectionReason.hoursIntensity),
        );

        await controller.undoLastVerdict();
        expect(controller.reactionFor(roleId).verdict, ReactionVerdict.unrated);
        expect(controller.canUndo, isFalse);
      },
    );

    test('preserves raw corrupt JSON in backup and memory, and recovers on Reset Fresh', () async {
      const badJson = '{broken-json';
      final store = InMemoryStateStore(
        loadOverride: const LoadCorrupt(rawJson: badJson),
        allowBackupWrite: false,
      );
      final urlAdapter = InMemoryUrlFragmentAdapter();
      final controller = AppController(
        store: store,
        urlFragmentAdapter: urlAdapter,
      );
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });

      await controller.initialize();
      expect(controller.storageHealth, StorageHealth.corruptBackupReady);
      expect(controller.recoveryRawJson, badJson);

      store.loadOverride = null;
      await controller.resetCorruptStorageFresh();
      expect(controller.storageHealth, StorageHealth.normal);
      expect(controller.recoveryRawJson, isNull);
    });

    test('protects future schemaVersion in read-only mode without overwriting storage', () async {
      final store = InMemoryStateStore(
        loadOverride: const LoadUnsupportedVersion(
          foundVersion: 2,
          rawJson: '{"sv":2}',
        ),
      );
      final urlAdapter = InMemoryUrlFragmentAdapter();
      final controller = AppController(
        store: store,
        urlFragmentAdapter: urlAdapter,
      );
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });

      await controller.initialize();
      expect(controller.storageHealth, StorageHealth.unsupportedFutureVersion);
      expect(controller.unsupportedFoundVersion, 2);

      final savesBefore = store.saveCount;
      await controller.setVerdict(
        'tektronix-hardware-test',
        ReactionVerdict.wouldTry,
      );
      expect(store.saveCount, savesBefore);
    });

    test(
      'switches to in-memory fallback when mid-session save hits QuotaExceeded',
      () async {
        final store = InMemoryStateStore(
          saveOverride: const SaveQuotaExceeded(),
        );
        final urlAdapter = InMemoryUrlFragmentAdapter();
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await controller.initialize();
        await controller.setVerdict(
          'keysight-applications',
          ReactionVerdict.wouldTry,
        );
        expect(controller.storageHealth, StorageHealth.memoryFallback);
        expect(
          controller.reactionFor('keysight-applications').verdict,
          ReactionVerdict.wouldTry,
        );
      },
    );

    test(
      'opens #s= snapshot and pasted JSON without mutating local state',
      () async {
        final localInitial = UserState(
          reactions: const <String, RoleReaction>{
            'tektronix-hardware-test': RoleReaction(
              verdict: ReactionVerdict.maybe,
            ),
          },
        );
        final shared = UserState(
          reactions: const <String, RoleReaction>{
            'keysight-applications': RoleReaction(
              verdict: ReactionVerdict.wouldTry,
            ),
          },
        );
        const codec = DefaultSnapshotCodec();
        final fragment =
            (codec.encodeSnapshot(shared) as EncodeUrlOk).hashFragment;

        final store = InMemoryStateStore(initialState: localInitial);
        final urlAdapter = InMemoryUrlFragmentAdapter(fragment);
        final controller = AppController(
          store: store,
          urlFragmentAdapter: urlAdapter,
        );
        addTearDown(() async {
          controller.dispose();
          await urlAdapter.dispose();
        });

        await controller.initialize();
        expect(controller.isViewingSnapshot, isTrue);
        expect(
          controller.reactionFor('keysight-applications').verdict,
          ReactionVerdict.wouldTry,
        );
        expect(
          controller.localState.reactions['tektronix-hardware-test']?.verdict,
          ReactionVerdict.maybe,
        );

        controller.dismissSnapshotViewer();
        expect(controller.isViewingSnapshot, isFalse);
        expect(urlAdapter.clearCount, 1);
        expect(
          controller.reactionFor('tektronix-hardware-test').verdict,
          ReactionVerdict.maybe,
        );

        final pasteRes = controller.inspectPastedJson(codec.encodeJson(shared));
        expect(pasteRes, isA<DecodeOk<UserState>>());
        expect(controller.isViewingSnapshot, isTrue);
      },
    );

    test('deduplicates #b= role bundles on repeated imports', () async {
      const codec = DefaultSnapshotCodec();
      final role = RoleEntry(
        id: 'custom-thorlabs-1',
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
        axisPositions: const <PreferenceAxis, double>{
          PreferenceAxis.hardwareVsCode: 0.2,
          PreferenceAxis.researchVsProcess: 0.5,
          PreferenceAxis.startupVsEnterprise: 0.5,
          PreferenceAxis.labVsDesk: 0.2,
          PreferenceAxis.commercialVsDefense: 0.2,
        },
        statements: const <StatementItem>[],
        isCustom: true,
      );
      final bundle = RoleBundle(
        bundleTitle: 'Optics Pack',
        roles: <RoleEntry>[role],
      );
      final fragment = (codec.encodeBundle(bundle) as EncodeUrlOk).hashFragment;

      final store = InMemoryStateStore();
      final urlAdapter = InMemoryUrlFragmentAdapter(fragment);
      final controller = AppController(
        store: store,
        urlFragmentAdapter: urlAdapter,
      );
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });

      await controller.initialize();
      expect(controller.viewMode, AppViewMode.bundleImportPrompt);
      final addedFirst = await controller.confirmBundleImport();
      expect(addedFirst, 1);

      urlAdapter.emitFragment(fragment);
      await Future<void>.delayed(Duration.zero);
      expect(controller.viewMode, AppViewMode.bundleImportPrompt);
      final addedSecond = await controller.confirmBundleImport();
      expect(addedSecond, 0);
    });

    test('supports leaf-only Action Plan toggles, private notes, read-only guards, snapshot preservation, and summary progress', () async {
      final store = InMemoryStateStore();
      final urlAdapter = InMemoryUrlFragmentAdapter();
      final controller = AppController(
        store: store,
        urlFragmentAdapter: urlAdapter,
      );
      addTearDown(() async {
        controller.dispose();
        await urlAdapter.dispose();
      });

      await controller.initialize();
      final item = controller.catalog.actionPlanItems.first;
      expect(controller.completedActionCount, 0);
      expect(
        controller.buildMarkdownSummary(),
        isNot(contains('Action Plan Progress')),
      );

      // Partial -> Checked -> Unchecked transitions.
      await controller.toggleActionSubStep(item.id, item.subSteps.first.id);
      expect(controller.completedSubStepCount(item), 1);
      expect(controller.isActionItemCompleted(item), isFalse);
      expect(controller.canUndo, isFalse);

      await controller.toggleActionItem(item.id);
      expect(controller.isActionItemCompleted(item), isTrue);
      expect(controller.completedActionCount, 1);
      expect(
        controller.buildMarkdownSummary(),
        contains('Completed 1 of 14 items.'),
      );

      // Private note clamping, unknown-ID rejection, and unchanged short-circuit.
      final savesBeforeUnknown = store.saveCount;
      await controller.setActionNote('unknown-item-id', 'Ignored');
      expect(store.saveCount, savesBeforeUnknown);

      await controller.setActionNote(item.id, 'Note for advisor');
      expect(controller.actionNoteFor(item.id), 'Note for advisor');
      final savesAfterNote = store.saveCount;
      await controller.setActionNote(item.id, 'Note for advisor');
      expect(store.saveCount, savesAfterNote);

      // Importing an older snapshot without ac/an preserves local action progress & notes.
      const codec = DefaultSnapshotCodec();
      final olderSnapshot = UserState(
        reactions: const <String, RoleReaction>{
          'tektronix-hardware-test': RoleReaction(
            verdict: ReactionVerdict.wouldTry,
          ),
        },
      );
      controller.inspectPastedJson(codec.encodeJson(olderSnapshot));
      expect(controller.canEditActive, isFalse);
      await controller.toggleActionItem(item.id);
      expect(controller.localState.completedActionIds, isNotEmpty);

      await controller.importViewedSnapshotIntoLocal();
      expect(controller.isActionItemCompleted(item), isTrue);
      expect(controller.actionNoteFor(item.id), 'Note for advisor');
    });
  });
}
