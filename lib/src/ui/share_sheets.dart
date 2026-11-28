/// Share/export sheet, paste/bundle import dialogs, and recovery banners.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../domain/snapshot_codec.dart';
import '../state/app_controller.dart';
import '../storage/browser_actions.dart';

typedef ClipboardWriter = Future<void> Function(String text);

Future<void> _defaultCopyToClipboard(String text) =>
    Clipboard.setData(ClipboardData(text: text));

/// Opens the modal bottom sheet for sharing links, JSON, summaries, and backups.
Future<void> showShareExportSheet(
  BuildContext context, {
  required AppController controller,
  required BrowserActions browserActions,
  Future<void> Function(String text)? copyToClipboard,
}) {
  final writer = copyToClipboard ?? _defaultCopyToClipboard;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => _ShareExportSheet(
      controller: controller,
      browserActions: browserActions,
      copyToClipboard: writer,
    ),
  );
}

/// Opens a dialog where the user can paste an emailed JSON snapshot.
Future<void> showPasteJsonDialog(
  BuildContext context, {
  required AppController controller,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _PasteJsonDialog(controller: controller),
  );
}

/// Opens a confirmation dialog for importing a pending `#b=` role bundle.
Future<void> showBundleImportDialog(
  BuildContext context, {
  required AppController controller,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => _BundleImportDialog(controller: controller),
  );
}

/// Banner shown at the top of the shell while viewing a shared snapshot read-only.
class SnapshotViewerBanner extends StatelessWidget {
  const SnapshotViewerBanner({
    super.key,
    required this.controller,
    this.copyToClipboard,
  });

  final AppController controller;
  final Future<void> Function(String text)? copyToClipboard;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (!controller.isViewingSnapshot) {
          return const SizedBox.shrink();
        }
        final colors = Theme.of(context).colorScheme;
        return Material(
          color: colors.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.visibility_outlined,
                      size: 18,
                      color: colors.onSecondaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Viewing shared snapshot — your local state is untouched',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colors.onSecondaryContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    OutlinedButton(
                      onPressed: () => _copyWithFallback(
                        context,
                        controller.buildMarkdownSummary(),
                        copyToClipboard ?? _defaultCopyToClipboard,
                        label: 'Summary',
                      ),
                      child: const Text('Copy Summary'),
                    ),
                    FilledButton(
                      onPressed: controller.importViewedSnapshotIntoLocal,
                      child: const Text('Import into This Browser'),
                    ),
                    TextButton(
                      onPressed: controller.dismissSnapshotViewer,
                      child: const Text('Close'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Banner reporting storage health issues (corrupt data, future schema, memory mode).
class StorageHealthBanner extends StatelessWidget {
  const StorageHealthBanner({
    super.key,
    required this.controller,
    required this.browserActions,
  });

  final AppController controller;
  final BrowserActions browserActions;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return switch (controller.storageHealth) {
          StorageHealth.normal => const SizedBox.shrink(),
          StorageHealth.corruptBackupReady => _CorruptBackupBanner(
            controller: controller,
            browserActions: browserActions,
          ),
          StorageHealth.unsupportedFutureVersion => _FutureVersionBanner(
            controller: controller,
            browserActions: browserActions,
          ),
          StorageHealth.memoryFallback => _MemoryFallbackBanner(
            controller: controller,
            browserActions: browserActions,
          ),
        };
      },
    );
  }
}

class _ShareExportSheet extends StatefulWidget {
  const _ShareExportSheet({
    required this.controller,
    required this.browserActions,
    required this.copyToClipboard,
  });

  final AppController controller;
  final BrowserActions browserActions;
  final ClipboardWriter copyToClipboard;

  @override
  State<_ShareExportSheet> createState() => _ShareExportSheetState();
}

class _ShareExportSheetState extends State<_ShareExportSheet> {
  bool _includeResumeEdits = false;
  String? _inlineWarning;
  String? _inlineStatus;

  @override
  Widget build(BuildContext context) {
    final hasCustomRoles = widget.controller.activeState.customRoles.isNotEmpty;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Share & Export Snapshot',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _includeResumeEdits,
              title: const Text('Include local resume edits'),
              subtitle: const Text(
                'Off by default so personal resume wording stays local unless opted in.',
              ),
              onChanged: (value) =>
                  setState(() => _includeResumeEdits = value ?? false),
            ),
            if (_inlineWarning != null)
              _SheetNoticeBox(message: _inlineWarning!, isError: true),
            if (_inlineStatus != null)
              _SheetNoticeBox(message: _inlineStatus!, isError: false),
            const SizedBox(height: 8),
            _SheetActionTile(
              icon: Icons.link,
              title: 'Copy Share Link',
              subtitle: 'Encodes your ratings into a compact #s= URL.',
              onTap: _copyShareLink,
            ),
            _SheetActionTile(
              icon: Icons.data_object,
              title: 'Copy JSON',
              subtitle: 'Copies canonical JSON for email or backup.',
              onTap: _copyJson,
            ),
            _SheetActionTile(
              icon: Icons.summarize_outlined,
              title: 'Copy Readable Summary',
              subtitle: 'Copies top tracks, guardrails, and Would Try roles.',
              onTap: _copySummary,
            ),
            _SheetActionTile(
              icon: Icons.download_outlined,
              title: 'Download .json',
              subtitle: 'Saves a full local backup file.',
              onTap: _downloadBackupJson,
            ),
            if (hasCustomRoles)
              _SheetActionTile(
                icon: Icons.work_outline,
                title: 'Export Custom Role Bundle (#b=)',
                subtitle:
                    'Shares your custom postings without personal ratings.',
                onTap: _exportCustomBundle,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyShareLink() async {
    final res = widget.controller.encodeCurrentSnapshot(
      includeResumeEdits: _includeResumeEdits,
    );
    await _handleEncodeResult(
      res,
      successLabel: 'Share link',
      overflowText: (chars) =>
          'Snapshot is $chars chars (over 2,000-char URL limit). Use Copy JSON or Download .json instead.',
    );
  }

  Future<void> _exportCustomBundle() async {
    final res = widget.controller.encodeCustomRoleBundle();
    await _handleEncodeResult(
      res,
      successLabel: 'Custom role bundle link',
      overflowText: (chars) =>
          'Custom role bundle is $chars chars (over 2,000-char URL limit). Use Copy JSON or Download .json instead.',
    );
  }

  Future<void> _handleEncodeResult(
    EncodeResult res, {
    required String successLabel,
    required String Function(int chars) overflowText,
  }) async {
    switch (res) {
      case EncodeUrlOk(:final hashFragment):
        final fullUrl = '${widget.browserActions.shareBaseUri()}$hashFragment';
        await _copyInsideSheet(fullUrl, successLabel);
      case EncodeOverflowToJson(:final encodedChars):
        setState(() {
          _inlineStatus = null;
          _inlineWarning = overflowText(encodedChars);
        });
    }
  }

  Future<void> _copyJson() async {
    final json = widget.controller.encodeCurrentJson(
      includeResumeEdits: _includeResumeEdits,
    );
    await _copyInsideSheet(json, 'JSON snapshot');
  }

  Future<void> _copySummary() async {
    final summary = widget.controller.buildMarkdownSummary();
    await _copyInsideSheet(summary, 'Readable summary');
  }

  void _downloadBackupJson() {
    final fullJson = widget.controller.encodeCurrentJson(
      includeResumeEdits: true,
    );
    widget.browserActions.downloadTextFile(
      'physics-job-explorer-backup.json',
      fullJson,
    );
    setState(() {
      _inlineWarning = null;
      _inlineStatus = 'Downloaded physics-job-explorer-backup.json.';
    });
  }

  Future<void> _copyInsideSheet(String text, String label) async {
    final copied = await _copyWithFallback(
      context,
      text,
      widget.copyToClipboard,
      label: label,
    );
    if (!mounted) return;
    setState(() {
      _inlineWarning = null;
      _inlineStatus = copied ? '$label copied to clipboard.' : null;
    });
  }
}

class _SheetNoticeBox extends StatelessWidget {
  const _SheetNoticeBox({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = isError ? colors.errorContainer : colors.primaryContainer;
    final fg = isError ? colors.onErrorContainer : colors.onPrimaryContainer;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(message, style: TextStyle(color: fg)),
    );
  }
}

class _SheetActionTile extends StatelessWidget {
  const _SheetActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
    );
  }
}

class _PasteJsonDialog extends StatefulWidget {
  const _PasteJsonDialog({required this.controller});

  final AppController controller;

  @override
  State<_PasteJsonDialog> createState() => _PasteJsonDialogState();
}

class _PasteJsonDialogState extends State<_PasteJsonDialog> {
  final TextEditingController _jsonController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _jsonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Paste Shared JSON Snapshot'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              TextField(
                controller: _jsonController,
                minLines: 5,
                maxLines: 10,
                decoration: InputDecoration(
                  labelText: 'Snapshot JSON',
                  hintText: 'Paste JSON received by email...',
                  errorText: _errorMessage,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _inspect,
          child: const Text('Inspect Snapshot'),
        ),
      ],
    );
  }

  void _inspect() {
    final result = widget.controller.inspectPastedJson(_jsonController.text);
    switch (result) {
      case DecodeOk<UserState>():
        Navigator.of(context).pop();
      case DecodeErr<UserState>(:final message):
        setState(() => _errorMessage = message);
    }
  }
}

class _BundleImportDialog extends StatelessWidget {
  const _BundleImportDialog({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final bundle = controller.pendingBundle;
    final title = bundle?.bundleTitle ?? 'Shared Role Bundle';
    final count = bundle?.roles.length ?? 0;
    return AlertDialog(
      title: Text(title),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '$count role posting${count == 1 ? '' : 's'} ready to import into your custom roles.',
              ),
              if (bundle != null && bundle.roles.isNotEmpty) ...<Widget>[
                const SizedBox(height: 10),
                for (final role in bundle.roles)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• ${role.title} (${role.company})'),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            controller.cancelBundleImport();
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () async {
            await controller.confirmBundleImport();
            if (!context.mounted) return;
            Navigator.of(context).pop();
          },
          child: const Text('Import Postings'),
        ),
      ],
    );
  }
}

class _CorruptBackupBanner extends StatelessWidget {
  const _CorruptBackupBanner({
    required this.controller,
    required this.browserActions,
  });

  final AppController controller;
  final BrowserActions browserActions;

  @override
  Widget build(BuildContext context) {
    return _HealthBannerFrame(
      isError: true,
      icon: Icons.warning_amber_rounded,
      message: 'Saved browser data was unreadable. A backup copy was preserved before loading defaults.',
      actions: <Widget>[
        OutlinedButton(
          onPressed: () => browserActions.downloadTextFile(
            'corrupt-backup.json',
            controller.recoveryRawJson ?? '',
          ),
          child: const Text('Download Backup'),
        ),
        FilledButton(
          onPressed: controller.resetCorruptStorageFresh,
          child: const Text('Reset Fresh'),
        ),
      ],
    );
  }
}

class _FutureVersionBanner extends StatelessWidget {
  const _FutureVersionBanner({
    required this.controller,
    required this.browserActions,
  });

  final AppController controller;
  final BrowserActions browserActions;

  @override
  Widget build(BuildContext context) {
    final foundVersion = controller.unsupportedFoundVersion;
    final versionText = foundVersion == null ? 'newer' : 'v$foundVersion';
    return _HealthBannerFrame(
      isError: true,
      icon: Icons.system_update_alt_outlined,
      message:
          'Local storage uses schema $versionText, which is newer than this app build. Editing is paused to protect your data.',
      actions: <Widget>[
        FilledButton(
          onPressed: browserActions.reloadPage,
          child: const Text('Reload Latest App'),
        ),
        OutlinedButton(
          onPressed: () => browserActions.downloadTextFile(
            'future-version-backup.json',
            controller.recoveryRawJson ?? '',
          ),
          child: const Text('Download Raw Backup'),
        ),
      ],
    );
  }
}

class _MemoryFallbackBanner extends StatelessWidget {
  const _MemoryFallbackBanner({
    required this.controller,
    required this.browserActions,
  });

  final AppController controller;
  final BrowserActions browserActions;

  @override
  Widget build(BuildContext context) {
    return _HealthBannerFrame(
      isError: false,
      icon: Icons.memory_outlined,
      message: 'Browser storage is unavailable or full. Changes are kept in memory for this session only.',
      actions: <Widget>[
        OutlinedButton(
          onPressed: () => browserActions.downloadTextFile(
            'physics-job-explorer-backup.json',
            controller.encodeCurrentJson(includeResumeEdits: true),
          ),
          child: const Text('Download Backup'),
        ),
      ],
    );
  }
}

class _HealthBannerFrame extends StatelessWidget {
  const _HealthBannerFrame({
    required this.isError,
    required this.icon,
    required this.message,
    required this.actions,
  });

  final bool isError;
  final IconData icon;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = isError ? colors.errorContainer : colors.tertiaryContainer;
    final fg = isError ? colors.onErrorContainer : colors.onTertiaryContainer;
    return Material(
      color: bg,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: fg, fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: actions),
          ],
        ),
      ),
    );
  }
}

Future<bool> _copyWithFallback(
  BuildContext context,
  String text,
  ClipboardWriter writer, {
  required String label,
}) async {
  try {
    await writer(text);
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
