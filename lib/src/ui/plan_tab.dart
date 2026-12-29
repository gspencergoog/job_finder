/// Interactive Action Plan tab displaying the 14 Winter Break and Spring 2027
/// checklist items, sub-steps, external links, PII-free copyable templates, and
/// local per-item notes.
library;

import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../state/app_controller.dart';
import 'theme.dart';
import 'ui_actions.dart';

/// Interactive Action Plan checklist tab backed by [AppController].
class PlanTab extends StatefulWidget {
  const PlanTab({
    super.key,
    required this.controller,
    this.copyToClipboard,
    this.launchExternalUrl,
  });

  /// Application state controller supplying Action Plan items and mutations.
  final AppController controller;

  /// Optional clipboard writer override for tests.
  final ClipboardWriter? copyToClipboard;

  /// Optional external URL launcher override for tests.
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  State<PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends State<PlanTab> {
  ActionPhase? _selectedPhase;
  final Set<String> _expandedItemIds = <String>{};

  void _selectPhase(ActionPhase? phase) {
    if (_selectedPhase == phase) return;
    setState(() => _selectedPhase = phase);
  }

  void _toggleExpanded(String itemId) {
    setState(() {
      if (!_expandedItemIds.remove(itemId)) {
        _expandedItemIds.add(itemId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final items = controller.catalog.actionPlanItems;
        final canEdit = controller.canEditActive;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _ActionProgressCard(
                    completedCount: controller.completedActionCount,
                    totalCount: items.length,
                    canEdit: canEdit,
                  ),
                  const SizedBox(height: 16),
                  _SprintFilterBar(
                    selectedPhase: _selectedPhase,
                    onSelected: _selectPhase,
                  ),
                  const SizedBox(height: 16),
                  ..._buildPhaseSections(items, canEdit),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildPhaseSections(List<ActionPlanItem> items, bool canEdit) {
    final phases = _selectedPhase == null
        ? ActionPhase.values
        : <ActionPhase>[_selectedPhase!];
    final showHeaders = _selectedPhase == null;
    final sections = <Widget>[];

    for (var i = 0; i < phases.length; i++) {
      final phase = phases[i];
      final phaseItems = items.where((item) => item.phase == phase).toList();
      if (phaseItems.isEmpty) continue;
      if (sections.isNotEmpty) {
        sections.add(const SizedBox(height: 20));
      }
      sections.add(
        _PhaseSection(
          phase: phase,
          items: phaseItems,
          showHeader: showHeaders,
          controller: widget.controller,
          canEdit: canEdit,
          expandedItemIds: _expandedItemIds,
          onToggleExpanded: _toggleExpanded,
          copyToClipboard: widget.copyToClipboard,
          launchExternalUrl: widget.launchExternalUrl,
        ),
      );
    }
    return sections;
  }
}

class _ActionProgressCard extends StatelessWidget {
  const _ActionProgressCard({
    required this.completedCount,
    required this.totalCount,
    required this.canEdit,
  });

  final int completedCount;
  final int totalCount;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = totalCount == 0 ? 0.0 : completedCount / totalCount;
    final percent = (progress * 100).round();

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 6,
              children: <Widget>[
                Text(
                  'Completed $completedCount of $totalCount items',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '$percent%',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(value: progress, minHeight: 8),
            ),
            if (!canEdit) ...<Widget>[
              const SizedBox(height: 10),
              Text(
                'Read-only mode: you can still expand items, open links, and copy templates.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SprintFilterBar extends StatelessWidget {
  const _SprintFilterBar({
    required this.selectedPhase,
    required this.onSelected,
  });

  final ActionPhase? selectedPhase;
  final ValueChanged<ActionPhase?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        ChoiceChip(
          label: const Text('All'),
          selected: selectedPhase == null,
          onSelected: (_) => onSelected(null),
        ),
        for (final phase in ActionPhase.values)
          ChoiceChip(
            label: Text(phase.label),
            selected: selectedPhase == phase,
            onSelected: (_) => onSelected(phase),
          ),
      ],
    );
  }
}

class _PhaseSection extends StatelessWidget {
  const _PhaseSection({
    required this.phase,
    required this.items,
    required this.showHeader,
    required this.controller,
    required this.canEdit,
    required this.expandedItemIds,
    required this.onToggleExpanded,
    required this.copyToClipboard,
    required this.launchExternalUrl,
  });

  final ActionPhase phase;
  final List<ActionPlanItem> items;
  final bool showHeader;
  final AppController controller;
  final bool canEdit;
  final Set<String> expandedItemIds;
  final ValueChanged<String> onToggleExpanded;
  final ClipboardWriter? copyToClipboard;
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  Widget build(BuildContext context) {
    final completedInPhase = items
        .where(controller.isActionItemCompleted)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showHeader) ...<Widget>[
          _PhaseSectionHeader(
            phase: phase,
            completedCount: completedInPhase,
            totalCount: items.length,
          ),
          const SizedBox(height: 10),
        ],
        for (var i = 0; i < items.length; i++) ...<Widget>[
          _ActionPlanItemCard(
            key: ValueKey<String>('action-card-${items[i].id}'),
            item: items[i],
            controller: controller,
            canEdit: canEdit,
            isExpanded: expandedItemIds.contains(items[i].id),
            onToggleExpanded: () => onToggleExpanded(items[i].id),
            copyToClipboard: copyToClipboard,
            launchExternalUrl: launchExternalUrl,
          ),
          if (i < items.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _PhaseSectionHeader extends StatelessWidget {
  const _PhaseSectionHeader({
    required this.phase,
    required this.completedCount,
    required this.totalCount,
  });

  final ActionPhase phase;
  final int completedCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: <Widget>[
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            Text(
              phase.label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              phase.window,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        Text(
          '$completedCount/$totalCount done',
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ActionPlanItemCard extends StatelessWidget {
  const _ActionPlanItemCard({
    super.key,
    required this.item,
    required this.controller,
    required this.canEdit,
    required this.isExpanded,
    required this.onToggleExpanded,
    required this.copyToClipboard,
    required this.launchExternalUrl,
  });

  final ActionPlanItem item;
  final AppController controller;
  final bool canEdit;
  final bool isExpanded;
  final VoidCallback onToggleExpanded;
  final ClipboardWriter? copyToClipboard;
  final ExternalUrlLauncher? launchExternalUrl;

  bool? _tristateValue(bool isComplete, int doneSubSteps, int totalSubSteps) {
    if (isComplete) return true;
    if (doneSubSteps > 0 && doneSubSteps < totalSubSteps) return null;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final isComplete = controller.isActionItemCompleted(item);
    final doneSubSteps = controller.completedSubStepCount(item);
    final totalSubSteps = item.subSteps.length;
    final checkboxValue = _tristateValue(
      isComplete,
      doneSubSteps,
      totalSubSteps,
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _ActionItemHeader(
              item: item,
              checkboxValue: checkboxValue,
              doneSubSteps: doneSubSteps,
              totalSubSteps: totalSubSteps,
              canEdit: canEdit,
              isExpanded: isExpanded,
              onToggleItem: () => controller.toggleActionItem(item.id),
              onToggleExpanded: onToggleExpanded,
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: isExpanded
                  ? _ActionItemDetails(
                      item: item,
                      controller: controller,
                      canEdit: canEdit,
                      copyToClipboard: copyToClipboard,
                      launchExternalUrl: launchExternalUrl,
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionItemHeader extends StatelessWidget {
  const _ActionItemHeader({
    required this.item,
    required this.checkboxValue,
    required this.doneSubSteps,
    required this.totalSubSteps,
    required this.canEdit,
    required this.isExpanded,
    required this.onToggleItem,
    required this.onToggleExpanded,
  });

  final ActionPlanItem item;
  final bool? checkboxValue;
  final int doneSubSteps;
  final int totalSubSteps;
  final bool canEdit;
  final bool isExpanded;
  final VoidCallback onToggleItem;
  final VoidCallback onToggleExpanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Checkbox(
          key: ValueKey<String>('action-checkbox-${item.id}'),
          tristate: true,
          value: checkboxValue,
          onChanged: canEdit ? (_) => onToggleItem() : null,
        ),
        Expanded(
          child: InkWell(
            onTap: onToggleExpanded,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: <Widget>[
                      _TimeframePill(label: item.timeframe),
                      if (totalSubSteps > 0)
                        _SubStepBadge(done: doneSubSteps, total: totalSubSteps),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.summary,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          key: ValueKey<String>('action-expand-${item.id}'),
          tooltip: isExpanded ? 'Collapse details' : 'Expand details',
          onPressed: onToggleExpanded,
          icon: Icon(isExpanded ? Icons.expand_less : Icons.expand_more),
        ),
      ],
    );
  }
}

class _TimeframePill extends StatelessWidget {
  const _TimeframePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _SubStepBadge extends StatelessWidget {
  const _SubStepBadge({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sentiment = ChipSentimentColors.of(context);
    final Color background;
    final Color foreground;
    if (done >= total) {
      background = sentiment.likedBackground;
      foreground = sentiment.likedForeground;
    } else if (done > 0) {
      background = sentiment.maybeBackground;
      foreground = sentiment.maybeForeground;
    } else {
      background = theme.colorScheme.surfaceContainerHighest;
      foreground = theme.colorScheme.onSurfaceVariant;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$done/$total',
        style: theme.textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ActionItemDetails extends StatelessWidget {
  const _ActionItemDetails({
    required this.item,
    required this.controller,
    required this.canEdit,
    required this.copyToClipboard,
    required this.launchExternalUrl,
  });

  final ActionPlanItem item;
  final AppController controller;
  final bool canEdit;
  final ClipboardWriter? copyToClipboard;
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Divider(height: 20),
          if (item.details.isNotEmpty) ...<Widget>[
            _DetailBulletsList(details: item.details),
            const SizedBox(height: 12),
          ],
          if (item.subSteps.isNotEmpty) ...<Widget>[
            _SubStepsSection(
              item: item,
              controller: controller,
              canEdit: canEdit,
            ),
            const SizedBox(height: 12),
          ],
          if (item.links.isNotEmpty) ...<Widget>[
            _LinksSection(
              links: item.links,
              launchExternalUrl: launchExternalUrl,
            ),
            const SizedBox(height: 12),
          ],
          if (item.templates.isNotEmpty) ...<Widget>[
            _TemplatesSection(
              templates: item.templates,
              copyToClipboard: copyToClipboard,
            ),
            const SizedBox(height: 12),
          ],
          _ActionNoteField(
            key: ValueKey<String>('action-note-${item.id}'),
            storedNote: controller.actionNoteFor(item.id),
            isReadOnly: !canEdit,
            onChanged: (value) => controller.setActionNote(item.id, value),
          ),
        ],
      ),
    );
  }
}

class _DetailBulletsList extends StatelessWidget {
  const _DetailBulletsList({required this.details});

  final List<String> details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        for (var i = 0; i < details.length; i++) ...<Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '•',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(details[i], style: theme.textTheme.bodyMedium),
              ),
            ],
          ),
          if (i < details.length - 1) const SizedBox(height: 6),
        ],
      ],
    );
  }
}

class _SubStepsSection extends StatelessWidget {
  const _SubStepsSection({
    required this.item,
    required this.controller,
    required this.canEdit,
  });

  final ActionPlanItem item;
  final AppController controller;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Sub-steps',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        for (final subStep in item.subSteps)
          CheckboxListTile(
            key: ValueKey<String>('action-substep-${subStep.id}'),
            value: controller.isActionSubStepCompleted(subStep.id),
            onChanged: canEdit
                ? (_) => controller.toggleActionSubStep(item.id, subStep.id)
                : null,
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(subStep.label, style: theme.textTheme.bodyMedium),
          ),
      ],
    );
  }
}

class _LinksSection extends StatelessWidget {
  const _LinksSection({required this.links, required this.launchExternalUrl});

  final List<RolePortal> links;
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Links',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final portal in links)
              ActionChip(
                avatar: const Icon(Icons.open_in_new, size: 16),
                label: Text(portal.label),
                onPressed: () => launchSafeExternalUrl(
                  portal.url,
                  launcher: launchExternalUrl,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _TemplatesSection extends StatelessWidget {
  const _TemplatesSection({
    required this.templates,
    required this.copyToClipboard,
  });

  final List<ActionCopyTemplate> templates;
  final ClipboardWriter? copyToClipboard;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          'Templates',
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < templates.length; i++) ...<Widget>[
          _TemplateCard(
            template: templates[i],
            copyToClipboard: copyToClipboard,
          ),
          if (i < templates.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template, required this.copyToClipboard});

  final ActionCopyTemplate template;
  final ClipboardWriter? copyToClipboard;

  Future<void> _copyTemplate(BuildContext context) async {
    final copied = await copyTextWithFallback(
      context,
      template.body,
      writer: copyToClipboard,
      label: template.title,
    );
    if (copied && context.mounted) {
      ScaffoldMessenger.maybeOf(context)
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Copied ${template.title}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              Text(
                template.title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () => _copyTemplate(context),
                icon: const Icon(Icons.copy_outlined, size: 16),
                label: const Text('Copy Template'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(template.body, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ActionNoteField extends StatefulWidget {
  const _ActionNoteField({
    super.key,
    required this.storedNote,
    required this.isReadOnly,
    required this.onChanged,
  });

  final String storedNote;
  final bool isReadOnly;
  final ValueChanged<String> onChanged;

  @override
  State<_ActionNoteField> createState() => _ActionNoteFieldState();
}

class _ActionNoteFieldState extends State<_ActionNoteField> {
  late final TextEditingController _noteController;
  final FocusNode _noteFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.storedNote);
  }

  @override
  void dispose() {
    _noteController.dispose();
    _noteFocusNode.dispose();
    super.dispose();
  }

  void _syncNoteText(String storedNote, bool isReadOnly) {
    final shouldSync =
        isReadOnly ||
        (!_noteFocusNode.hasFocus && _noteController.text != storedNote);
    if (shouldSync && _noteController.text != storedNote) {
      _noteController.value = TextEditingValue(
        text: storedNote,
        selection: TextSelection.collapsed(offset: storedNote.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    _syncNoteText(widget.storedNote, widget.isReadOnly);

    return TextField(
      controller: _noteController,
      focusNode: _noteFocusNode,
      readOnly: widget.isReadOnly,
      maxLength: kMaxActionNoteChars,
      minLines: 2,
      maxLines: 5,
      decoration: InputDecoration(
        labelText: 'Personal note (local only)',
        hintText: widget.isReadOnly
            ? 'Read-only mode'
            : 'Track contacts, deadlines, or next steps...',
      ),
      onChanged: widget.isReadOnly ? null : widget.onChanged,
    );
  }
}
