/// Web PWA entrypoint for Physics Job Explorer.
///
/// Disables Flutter's default `HashUrlStrategy` before `runApp` so `#s=` and
/// `#b=` share URL fragments are preserved synchronously on boot.
library;

import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import 'src/domain/preference_decoder.dart';
import 'src/domain/seed_catalog.dart';
import 'src/domain/snapshot_codec.dart';
import 'src/state/app_controller.dart';
import 'src/storage/web_browser_actions.dart';
import 'src/storage/web_local_state_store.dart';
import 'src/storage/web_url_fragment_adapter.dart';
import 'src/ui/app_shell.dart';

void main() {
  setUrlStrategy(null);
  final initialFragment = web.window.location.hash;

  final controller = AppController(
    store: const WebLocalStateStore(),
    urlFragmentAdapter: WebUrlFragmentAdapter(initialFragment: initialFragment),
    codec: const DefaultSnapshotCodec(),
    decoder: const PreferenceDecoder(),
    catalog: const SeedCatalog(),
  );
  controller.initialize();

  runApp(
    JobFinderApp(
      controller: controller,
      browserActions: const WebBrowserActions(),
    ),
  );
}
