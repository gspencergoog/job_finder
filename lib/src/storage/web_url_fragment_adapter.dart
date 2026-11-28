/// Browser `window.location.hash` implementation of [UrlFragmentAdapter].
///
/// Import this file only from web entrypoints (`lib/main.dart`).
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'url_fragment_adapter.dart';

/// Reads the synchronously captured initial hash, observes `hashchange`, and
/// strips consumed or invalid fragments via `history.replaceState`.
class WebUrlFragmentAdapter implements UrlFragmentAdapter {
  WebUrlFragmentAdapter({required this._initialFragment}) {
    _listener = (web.Event _) {
      if (!_controller.isClosed) {
        _controller.add(web.window.location.hash);
      }
    }.toJS;
    web.window.addEventListener('hashchange', _listener);
  }

  String _initialFragment;
  late final JSFunction _listener;
  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  @override
  String currentFragment() {
    if (_initialFragment.isNotEmpty) return _initialFragment;
    return web.window.location.hash;
  }

  @override
  Stream<String> onFragmentChanged() => _controller.stream;

  @override
  void clearFragment() {
    _initialFragment = '';
    try {
      final clean = Uri.parse(web.window.location.href).removeFragment();
      web.window.history.replaceState(null, '', clean.toString());
    } on Object {
      // Ignore history errors in restricted browser contexts.
    }
  }
}
