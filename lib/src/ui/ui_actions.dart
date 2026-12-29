/// Shared UI action helpers for safe external URL launching and clipboard
/// copying with a manual `SelectableText` fallback dialog.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../state/app_controller.dart';

/// Callback signature for copying text to the clipboard.
typedef ClipboardWriter = Future<void> Function(String text);

/// Callback signature for launching a validated external URL.
typedef ExternalUrlLauncher = Future<bool> Function(Uri uri);

/// Default clipboard writer backed by `Clipboard.setData`.
Future<void> defaultCopyToClipboard(String text) =>
    Clipboard.setData(ClipboardData(text: text));

/// Returns a validated `http://` or `https://` [Uri] with a non-empty host and
/// no parentheses, or `null` if [rawUrl] is unsafe or invalid.
Uri? parseSafeExternalUri(String rawUrl) {
  if (!AppController.isValidPortalUrl(rawUrl)) return null;
  return Uri.tryParse(rawUrl.trim());
}

/// Launches [rawUrl] only after verifying it is a valid `http://` or
/// `https://` URL via [parseSafeExternalUri].
Future<bool> launchSafeExternalUrl(
  String rawUrl, {
  ExternalUrlLauncher? launcher,
}) async {
  final uri = parseSafeExternalUri(rawUrl);
  if (uri == null) return false;
  try {
    if (launcher != null) {
      return await launcher(uri);
    }
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on Object {
    return false;
  }
}

/// Copies [text] via [writer] (defaulting to [defaultCopyToClipboard]),
/// opening a scrollable `SelectableText` fallback dialog if the clipboard write
/// throws.
///
/// Returns `true` if the clipboard write succeeded, or `false` if the fallback
/// dialog was shown (or [context] was unmounted).
Future<bool> copyTextWithFallback(
  BuildContext context,
  String text, {
  ClipboardWriter? writer,
  required String label,
}) async {
  final effectiveWriter = writer ?? defaultCopyToClipboard;
  try {
    await effectiveWriter(text);
    return true;
  } on Object {
    if (!context.mounted) return false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Copy $label Manually'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 320),
          child: SingleChildScrollView(child: SelectableText(text)),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
    return false;
  }
}
