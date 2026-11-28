/// Browser `package:web` implementation of [BrowserActions].
///
/// Import this file only from web entrypoints (`lib/main.dart`).
library;

import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'browser_actions.dart';

/// Executes file downloads, page reloads, and share-URI lookup via Web APIs.
class WebBrowserActions implements BrowserActions {
  const WebBrowserActions();

  @override
  void downloadTextFile(String filename, String content) {
    final parts = <JSAny>[content.toJS].toJS;
    final blob = web.Blob(
      parts,
      web.BlobPropertyBag(type: 'application/json;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement
      ..href = url
      ..download = filename
      ..style.display = 'none';
    web.document.body?.append(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(url);
  }

  @override
  void reloadPage() {
    web.window.location.reload();
  }

  @override
  Uri shareBaseUri() => Uri.parse(web.window.location.href).removeFragment();
}
