/// Tasting Deck and Track Explorer UI for rating concrete physics roles.
library;

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/models.dart';
import '../state/app_controller.dart';
import 'theme.dart';

enum _TasteSubView { deck, tracks }

enum _TrackFilter {
  all('All'),
  salariedPhysics('Salaried Physics'),
  openNow('All Open Now'),
  hourlyEngineering('Hourly / Eng'),
  westCoast('West Coast'),
  commercialOnly('Commercial Only'),
  unrated('Unrated');

  const _TrackFilter(this.label);

  final String label;
}

/// Primary exploration tab combining [TastingDeckView] and [TrackExplorerView].
class TasteTab extends StatefulWidget {
  const TasteTab({super.key, required this.controller});

  final AppController controller;

  @override
  State<TasteTab> createState() => _TasteTabState();
}

class _TasteTabState extends State<TasteTab> {
  _TasteSubView _subView = _TasteSubView.deck;

  void _openRoleInDeck(String roleId) {
    widget.controller.openRoleInDeck(roleId);
    setState(() => _subView = _TasteSubView.deck);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final profile = widget.controller.profile;
        return Column(
          children: <Widget>[
            _TasteTopHeader(
              subView: _subView,
              ratedCount: profile.ratedCount,
              totalCount: profile.totalCount,
              onSubViewChanged: (next) => setState(() => _subView = next),
            ),
            Expanded(
              child: switch (_subView) {
                _TasteSubView.deck => TastingDeckView(
                  controller: widget.controller,
                ),
                _TasteSubView.tracks => TrackExplorerView(
                  controller: widget.controller,
                  onSelectRole: _openRoleInDeck,
                ),
              },
            ),
          ],
        );
      },
    );
  }
}

class _TasteTopHeader extends StatelessWidget {
  const _TasteTopHeader({
    required this.subView,
    required this.ratedCount,
    required this.totalCount,
    required this.onSubViewChanged,
  });

  final _TasteSubView subView;
  final int ratedCount;
  final int totalCount;
  final ValueChanged<_TasteSubView> onSubViewChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = totalCount > 0 ? ratedCount / totalCount : 0.0;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: <Widget>[
                  SegmentedButton<_TasteSubView>(
                    segments: const <ButtonSegment<_TasteSubView>>[
                      ButtonSegment<_TasteSubView>(
                        value: _TasteSubView.deck,
                        label: Text('Deck'),
                        icon: Icon(Icons.style_outlined),
                      ),
                      ButtonSegment<_TasteSubView>(
                        value: _TasteSubView.tracks,
                        label: Text('Tracks'),
                        icon: Icon(Icons.view_list_outlined),
                      ),
                    ],
                    selected: <_TasteSubView>{subView},
                    onSelectionChanged: (selection) {
                      if (selection.isNotEmpty) {
                        onSubViewChanged(selection.first);
                      }
                    },
                  ),
                  Text(
                    '$ratedCount of $totalCount rated',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  minHeight: 6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Card-by-card tasting deck for reacting to roles and highlighting bullets.
class TastingDeckView extends StatefulWidget {
  const TastingDeckView({super.key, required this.controller});

  final AppController controller;

  @override
  State<TastingDeckView> createState() => _TastingDeckViewState();
}

class _TastingDeckViewState extends State<TastingDeckView> {
  final TextEditingController _noteController = TextEditingController();
  final FocusNode _noteFocusNode = FocusNode();
  String? _syncedRoleId;

  @override
  void dispose() {
    _noteController.dispose();
    _noteFocusNode.dispose();
    super.dispose();
  }

  void _syncNoteField(String roleId, String storedNote, bool isReadOnly) {
    final roleChanged = _syncedRoleId != roleId;
    final shouldOverwrite =
        roleChanged ||
        isReadOnly ||
        (!_noteFocusNode.hasFocus && _noteController.text != storedNote);
    if (shouldOverwrite && _noteController.text != storedNote) {
      _noteController.value = TextEditingValue(
        text: storedNote,
        selection: TextSelection.collapsed(offset: storedNote.length),
      );
    }
    _syncedRoleId = roleId;
  }

  Future<void> _handleVerdict(RoleEntry role, ReactionVerdict verdict) async {
    await widget.controller.setVerdict(role.id, verdict);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.hideCurrentSnackBar();
    messenger?.showSnackBar(
      SnackBar(
        content: Text('Marked "${role.title}" as ${verdict.label}'),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            widget.controller.undoLastVerdict();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final roles = widget.controller.allRoles;
    if (roles.isEmpty) {
      return const Center(child: Text('No roles available to explore.'));
    }

    final index = widget.controller.currentDeckIndex.clamp(0, roles.length - 1);
    final role = roles[index];
    final reaction = widget.controller.reactionFor(role.id);
    final isReadOnly = widget.controller.isViewingSnapshot;
    _syncNoteField(role.id, reaction.note, isReadOnly);

    final showTapHint = index == 0 && !widget.controller.tapHintDismissed;
    final showReasons =
        reaction.verdict == ReactionVerdict.maybe ||
        reaction.verdict == ReactionVerdict.hardNo;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _RoleHeader(role: role, verdict: reaction.verdict),
                      if (showTapHint) ...<Widget>[
                        const SizedBox(height: 12),
                        _TapHintBanner(
                          onDismiss: widget.controller.dismissTapHint,
                        ),
                      ],
                      const SizedBox(height: 16),
                      _StatementSectionList(
                        role: role,
                        reaction: reaction,
                        isReadOnly: isReadOnly,
                        onCycleChip: (statementId) => widget.controller
                            .cycleStatementChip(role.id, statementId),
                      ),
                      if (showReasons) ...<Widget>[
                        const SizedBox(height: 16),
                        _RejectionReasonTray(
                          verdict: reaction.verdict,
                          selectedReasons: reaction.reasons,
                          isReadOnly: isReadOnly,
                          onToggle: (reason) => widget.controller
                              .toggleRejectionReason(role.id, reason),
                        ),
                      ],
                      const SizedBox(height: 16),
                      TextField(
                        controller: _noteController,
                        focusNode: _noteFocusNode,
                        readOnly: isReadOnly,
                        minLines: 2,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                          hintText: 'Jot down questions, team impressions, or follow-ups...',
                        ),
                        onChanged: isReadOnly
                            ? null
                            : (text) =>
                                  widget.controller.setRoleNote(role.id, text),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _ReactionBar(
                currentVerdict: reaction.verdict,
                isReadOnly: isReadOnly,
                onSelectVerdict: (verdict) => _handleVerdict(role, verdict),
              ),
              const SizedBox(height: 12),
              _DeckNavigationBar(
                currentIndex: index,
                totalCount: roles.length,
                onPrevious: index > 0 ? widget.controller.previousCard : null,
                onNext: index < roles.length - 1
                    ? widget.controller.nextCard
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleHeader extends StatelessWidget {
  const _RoleHeader({required this.role, required this.verdict});

  final RoleEntry role;
  final ReactionVerdict verdict;

  Future<void> _launchPortal(BuildContext context, RolePortal portal) async {
    final uri = Uri.tryParse(portal.url.trim());
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return;
    }
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text('Could not open ${portal.label}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: <Widget>[
            _ListingCategoryPill(role: role),
            _InfoPill(
              label: role.track.displayName,
              background: scheme.secondaryContainer,
              foreground: scheme.onSecondaryContainer,
            ),
            if (role.isWestCoast)
              _InfoPill(
                label: 'West Coast',
                background: scheme.tertiaryContainer,
                foreground: scheme.onTertiaryContainer,
              ),
            if (role.isDefenseOrClearance)
              _InfoPill(
                label: 'Defense / Clearance',
                background: scheme.surfaceContainerHighest,
                foreground: scheme.onSurfaceVariant,
              ),
            if (verdict != ReactionVerdict.unrated)
              _VerdictBadge(verdict: verdict),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          role.title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          role.company,
          style: theme.textTheme.titleMedium?.copyWith(color: scheme.primary),
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.location_on_outlined,
              size: 16,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                role.location,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
        if (_hasRoleFacts(role)) ...<Widget>[
          const SizedBox(height: 10),
          _RoleFactsCard(role: role),
        ],
        if (role.portals.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: <Widget>[
              for (final portal in role.portals)
                ActionChip(
                  avatar: Icon(
                    portal.isSearchQuery ? Icons.search : Icons.open_in_new,
                    size: 16,
                  ),
                  label: Text(portal.label),
                  onPressed: () => _launchPortal(context, portal),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

bool _hasRoleFacts(RoleEntry role) =>
    role.salaryRange.isNotEmpty ||
    role.applyDeadline.isNotEmpty ||
    role.workSetting.isNotEmpty ||
    role.typicalSchedule.isNotEmpty ||
    role.hiringWindow.isNotEmpty ||
    role.keySkills.isNotEmpty;

class _RoleFactsCard extends StatelessWidget {
  const _RoleFactsCard({required this.role});

  final RoleEntry role;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: <Widget>[
              if (role.applyDeadline.isNotEmpty)
                _RoleFactItem(
                  icon: Icons.event_outlined,
                  label: 'Apply Deadline',
                  value: role.applyDeadline,
                  emphasize: true,
                ),
              if (role.salaryRange.isNotEmpty)
                _RoleFactItem(
                  icon: Icons.payments_outlined,
                  label: 'Est. Base Pay',
                  value: role.salaryRange,
                  emphasize: true,
                ),
              if (role.workSetting.isNotEmpty)
                _RoleFactItem(
                  icon: Icons.workspaces_outlined,
                  label: 'Setting',
                  value: role.workSetting,
                ),
              if (role.typicalSchedule.isNotEmpty)
                _RoleFactItem(
                  icon: Icons.schedule_outlined,
                  label: 'Schedule',
                  value: role.typicalSchedule,
                ),
              if (role.hiringWindow.isNotEmpty)
                _RoleFactItem(
                  icon: Icons.event_available_outlined,
                  label: 'Hiring Window',
                  value: role.hiringWindow,
                ),
            ],
          ),
          if (role.keySkills.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: <Widget>[
                for (final skill in role.keySkills)
                  _InfoPill(
                    label: skill,
                    background: scheme.surfaceContainerHighest,
                    foreground: scheme.onSurfaceVariant,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RoleFactItem extends StatelessWidget {
  const _RoleFactItem({
    required this.icon,
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            icon,
            size: 16,
            color: emphasize ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: emphasize ? scheme.primary : scheme.onSurface,
                  fontWeight: emphasize ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ListingCategoryPill extends StatelessWidget {
  const _ListingCategoryPill({required this.role});

  final RoleEntry role;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sentiment = ChipSentimentColors.of(context);
    if (role.isCustom && !role.isOpenListing) {
      return _InfoPill(
        label: 'Custom Role',
        background: scheme.surfaceContainerHighest,
        foreground: scheme.onSurfaceVariant,
      );
    }
    final (bg, fg) = switch (role.listingCategory) {
      ListingCategory.salariedPhysics => (
        sentiment.likedBackground,
        sentiment.likedForeground,
      ),
      ListingCategory.summerBridge => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
      ListingCategory.hourlyOrEngineering => (
        sentiment.maybeBackground,
        sentiment.maybeForeground,
      ),
      ListingCategory.sample => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    };
    return _InfoPill(
      label: role.listingCategory.badgeLabel,
      background: bg,
      foreground: fg,
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _VerdictBadge extends StatelessWidget {
  const _VerdictBadge({required this.verdict});

  final ReactionVerdict verdict;

  @override
  Widget build(BuildContext context) {
    final sentiment = ChipSentimentColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (verdict) {
      ReactionVerdict.wouldTry => (
        sentiment.likedBackground,
        sentiment.likedForeground,
      ),
      ReactionVerdict.maybe => (
        sentiment.maybeBackground,
        sentiment.maybeForeground,
      ),
      ReactionVerdict.hardNo => (
        sentiment.dislikedBackground,
        sentiment.dislikedForeground,
      ),
      ReactionVerdict.unrated => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
    };
    return _InfoPill(label: verdict.label, background: bg, foreground: fg);
  }
}

class _TapHintBanner extends StatelessWidget {
  const _TapHintBanner({required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.touch_app_outlined,
            size: 18,
            color: scheme.onPrimaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Tap any bullet: + sounds good, - no thanks',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            color: scheme.onPrimaryContainer,
            tooltip: 'Dismiss hint',
            visualDensity: VisualDensity.compact,
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}

class _StatementSectionList extends StatelessWidget {
  const _StatementSectionList({
    required this.role,
    required this.reaction,
    required this.isReadOnly,
    required this.onCycleChip,
  });

  final RoleEntry role;
  final RoleReaction reaction;
  final bool isReadOnly;
  final ValueChanged<String> onCycleChip;

  @override
  Widget build(BuildContext context) {
    final sections = <Widget>[];
    for (final category in StatementCategory.values) {
      final items = role.statements
          .where((statement) => statement.category == category)
          .toList();
      if (items.isEmpty) continue;
      if (sections.isNotEmpty) {
        sections.add(const SizedBox(height: 14));
      }
      sections.add(
        _StatementCategoryGroup(
          category: category,
          items: items,
          chipSentiments: reaction.chips,
          isReadOnly: isReadOnly,
          onCycleChip: onCycleChip,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: sections,
    );
  }
}

class _StatementCategoryGroup extends StatelessWidget {
  const _StatementCategoryGroup({
    required this.category,
    required this.items,
    required this.chipSentiments,
    required this.isReadOnly,
    required this.onCycleChip,
  });

  final StatementCategory category;
  final List<StatementItem> items;
  final Map<String, ChipSentiment> chipSentiments;
  final bool isReadOnly;
  final ValueChanged<String> onCycleChip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          category.heading,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        for (final item in items) ...<Widget>[
          _StatementChipTile(
            statement: item,
            sentiment: chipSentiments[item.id] ?? ChipSentiment.neutral,
            isReadOnly: isReadOnly,
            onTap: isReadOnly ? null : () => onCycleChip(item.id),
          ),
          const SizedBox(height: 6),
        ],
      ],
    );
  }
}

class _StatementChipTile extends StatelessWidget {
  const _StatementChipTile({
    required this.statement,
    required this.sentiment,
    required this.isReadOnly,
    required this.onTap,
  });

  final StatementItem statement;
  final ChipSentiment sentiment;
  final bool isReadOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final sentimentColors = ChipSentimentColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg, border, icon) = switch (sentiment) {
      ChipSentiment.liked => (
        sentimentColors.likedBackground,
        sentimentColors.likedForeground,
        sentimentColors.likedBorder,
        Icons.add_circle_outline,
      ),
      ChipSentiment.disliked => (
        sentimentColors.dislikedBackground,
        sentimentColors.dislikedForeground,
        sentimentColors.dislikedBorder,
        Icons.remove_circle_outline,
      ),
      ChipSentiment.neutral => (
        scheme.surfaceContainerLow,
        scheme.onSurface,
        scheme.outlineVariant,
        Icons.radio_button_unchecked,
      ),
    };

    return Semantics(
      button: true,
      enabled: !isReadOnly,
      excludeSemantics: true,
      label: '${statement.text} (${sentiment.label})',
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(icon, size: 18, color: fg),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    statement.text,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: fg),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RejectionReasonTray extends StatelessWidget {
  const _RejectionReasonTray({
    required this.verdict,
    required this.selectedReasons,
    required this.isReadOnly,
    required this.onToggle,
  });

  final ReactionVerdict verdict;
  final Set<RejectionReason> selectedReasons;
  final bool isReadOnly;
  final ValueChanged<RejectionReason> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prompt = verdict == ReactionVerdict.hardNo
        ? 'Why Hard no? (optional)'
        : 'Why Maybe? (optional)';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          prompt,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: <Widget>[
            for (final reason in RejectionReason.values)
              FilterChip(
                label: Text(reason.label),
                selected: selectedReasons.contains(reason),
                onSelected: isReadOnly ? null : (_) => onToggle(reason),
              ),
          ],
        ),
      ],
    );
  }
}

class _ReactionBar extends StatelessWidget {
  const _ReactionBar({
    required this.currentVerdict,
    required this.isReadOnly,
    required this.onSelectVerdict,
  });

  final ReactionVerdict currentVerdict;
  final bool isReadOnly;
  final ValueChanged<ReactionVerdict> onSelectVerdict;

  @override
  Widget build(BuildContext context) {
    final sentimentColors = ChipSentimentColors.of(context);
    return Row(
      children: <Widget>[
        Expanded(
          child: _ReactionButton(
            label: ReactionVerdict.hardNo.label,
            icon: Icons.thumb_down_outlined,
            selected: currentVerdict == ReactionVerdict.hardNo,
            selectedBackground: sentimentColors.dislikedBackground,
            selectedForeground: sentimentColors.dislikedForeground,
            onPressed: isReadOnly
                ? null
                : () => onSelectVerdict(ReactionVerdict.hardNo),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ReactionButton(
            label: ReactionVerdict.maybe.label,
            icon: Icons.help_outline,
            selected: currentVerdict == ReactionVerdict.maybe,
            selectedBackground: sentimentColors.maybeBackground,
            selectedForeground: sentimentColors.maybeForeground,
            onPressed: isReadOnly
                ? null
                : () => onSelectVerdict(ReactionVerdict.maybe),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ReactionButton(
            label: ReactionVerdict.wouldTry.label,
            icon: Icons.thumb_up_outlined,
            selected: currentVerdict == ReactionVerdict.wouldTry,
            selectedBackground: sentimentColors.likedBackground,
            selectedForeground: sentimentColors.likedForeground,
            onPressed: isReadOnly
                ? null
                : () => onSelectVerdict(ReactionVerdict.wouldTry),
          ),
        ),
      ],
    );
  }
}

class _ReactionButton extends StatelessWidget {
  const _ReactionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.selectedBackground,
    required this.selectedForeground,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color selectedBackground;
  final Color selectedForeground;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      backgroundColor: selected ? selectedBackground : null,
      foregroundColor: selected ? selectedForeground : scheme.onSurface,
      side: BorderSide(
        color: selected ? selectedForeground : scheme.outline,
        width: selected ? 1.5 : 1.0,
      ),
    );
    return OutlinedButton(
      style: style,
      onPressed: onPressed,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 18),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class _DeckNavigationBar extends StatelessWidget {
  const _DeckNavigationBar({
    required this.currentIndex,
    required this.totalCount,
    required this.onPrevious,
    required this.onNext,
  });

  final int currentIndex;
  final int totalCount;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        OutlinedButton.icon(
          onPressed: onPrevious,
          icon: const Icon(Icons.arrow_back, size: 18),
          label: const Text('Previous'),
        ),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              'Role ${currentIndex + 1} of $totalCount',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: onNext,
          icon: const Icon(Icons.arrow_forward, size: 18),
          iconAlignment: IconAlignment.end,
          label: const Text('Next'),
        ),
      ],
    );
  }
}

/// Filterable list of all eight career tracks jumping directly into the deck.
class TrackExplorerView extends StatefulWidget {
  const TrackExplorerView({
    super.key,
    required this.controller,
    required this.onSelectRole,
  });

  final AppController controller;
  final ValueChanged<String> onSelectRole;

  @override
  State<TrackExplorerView> createState() => _TrackExplorerViewState();
}

class _TrackExplorerViewState extends State<TrackExplorerView> {
  _TrackFilter _filter = _TrackFilter.all;

  bool _matchesFilter(RoleEntry role) {
    return switch (_filter) {
      _TrackFilter.all => true,
      _TrackFilter.salariedPhysics =>
        role.isOpenListing &&
            role.listingCategory == ListingCategory.salariedPhysics,
      _TrackFilter.openNow => role.isOpenListing,
      _TrackFilter.hourlyEngineering =>
        role.isOpenListing &&
            role.listingCategory == ListingCategory.hourlyOrEngineering,
      _TrackFilter.westCoast => role.isWestCoast,
      _TrackFilter.commercialOnly => !role.isDefenseOrClearance,
      _TrackFilter.unrated =>
        widget.controller.reactionFor(role.id).verdict ==
            ReactionVerdict.unrated,
    };
  }

  @override
  Widget build(BuildContext context) {
    final allRoles = widget.controller.allRoles;
    final trackWidgets = _filter == _TrackFilter.openNow
        ? _buildOpenCategoryCards(allRoles)
        : _buildTrackCards(allRoles);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: <Widget>[
                  for (final filter in _TrackFilter.values)
                    ChoiceChip(
                      label: Text(filter.label),
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (trackWidgets.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('No roles match the selected filter.'),
                  ),
                )
              else
                ...trackWidgets,
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTrackCards(List<RoleEntry> allRoles) {
    final cards = <Widget>[];
    for (final track in CareerTrackId.values) {
      final trackRoles = allRoles.where((r) => r.track == track).toList();
      final filtered = trackRoles.where(_matchesFilter).toList();
      if (filtered.isEmpty) continue;
      final ratedInTrack = trackRoles
          .where(
            (r) =>
                widget.controller.reactionFor(r.id).verdict !=
                ReactionVerdict.unrated,
          )
          .length;
      cards.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _TrackGroupCard(
            heading: track.displayName,
            roles: filtered,
            ratedCount: ratedInTrack,
            totalInGroup: trackRoles.length,
            verdictFor: (roleId) =>
                widget.controller.reactionFor(roleId).verdict,
            onSelectRole: widget.onSelectRole,
          ),
        ),
      );
    }
    return cards;
  }

  List<Widget> _buildOpenCategoryCards(List<RoleEntry> allRoles) {
    const groups = <(ListingCategory, String)>[
      (
        ListingCategory.salariedPhysics,
        'Salaried Full-Time Physics-Major Roles',
      ),
      (
        ListingCategory.summerBridge,
        'Optional Summer 2027 Research Bridges (Stipends)',
      ),
      (
        ListingCategory.hourlyOrEngineering,
        'Hourly & Aerospace Engineering Options',
      ),
    ];
    final cards = <Widget>[];
    for (final (category, heading) in groups) {
      final roles = allRoles
          .where((r) => r.isOpenListing && r.listingCategory == category)
          .toList();
      if (roles.isEmpty) continue;
      final rated = roles
          .where(
            (r) =>
                widget.controller.reactionFor(r.id).verdict !=
                ReactionVerdict.unrated,
          )
          .length;
      cards.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _TrackGroupCard(
            heading: heading,
            roles: roles,
            ratedCount: rated,
            totalInGroup: roles.length,
            verdictFor: (roleId) =>
                widget.controller.reactionFor(roleId).verdict,
            onSelectRole: widget.onSelectRole,
          ),
        ),
      );
    }
    return cards;
  }
}

class _TrackGroupCard extends StatelessWidget {
  const _TrackGroupCard({
    required this.heading,
    required this.roles,
    required this.ratedCount,
    required this.totalInGroup,
    required this.verdictFor,
    required this.onSelectRole,
  });

  final String heading;
  final List<RoleEntry> roles;
  final int ratedCount;
  final int totalInGroup;
  final ReactionVerdict Function(String roleId) verdictFor;
  final ValueChanged<String> onSelectRole;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      heading,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$ratedCount/$totalInGroup rated',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            for (final role in roles)
              ListTile(
                title: Text(role.title),
                subtitle: Text(_trackRoleSubtitle(role)),
                trailing: _VerdictBadge(verdict: verdictFor(role.id)),
                onTap: () => onSelectRole(role.id),
              ),
          ],
        ),
      ),
    );
  }
}

String _trackRoleSubtitle(RoleEntry role) {
  final parts = <String>[
    if (role.isOpenListing) role.listingCategory.badgeLabel,
    role.company,
    role.location,
    if (role.salaryRange.isNotEmpty) role.salaryRange,
  ];
  return parts.join(' · ');
}
