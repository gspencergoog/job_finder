/// Profile Decoder UI showing track rankings, five-axis spectrums,
/// dealbreaker guardrails, resume bullet translator, and alumni chat prompts.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../domain/preference_decoder.dart';
import '../state/app_controller.dart';
import 'theme.dart';

/// Displays decoded preference signals, share/import actions, and resume tools.
class ProfileTab extends StatefulWidget {
  const ProfileTab({
    super.key,
    required this.controller,
    required this.onOpenShare,
    required this.onOpenPasteJson,
  });

  final AppController controller;
  final VoidCallback onOpenShare;
  final VoidCallback onOpenPasteJson;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final profile = widget.controller.profile;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _ProfileHeaderRow(
                    profile: profile,
                    onOpenShare: widget.onOpenShare,
                    onOpenPasteJson: widget.onOpenPasteJson,
                  ),
                  const SizedBox(height: 16),
                  _TrackRankingsCard(profile: profile),
                  const SizedBox(height: 16),
                  _FiveAxisDecoderCard(axisScores: profile.axisScores),
                  const SizedBox(height: 16),
                  _GuardrailsCard(guardrails: profile.guardrails),
                  const SizedBox(height: 16),
                  _ResumeTranslatorCard(controller: widget.controller),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProfileHeaderRow extends StatelessWidget {
  const _ProfileHeaderRow({
    required this.profile,
    required this.onOpenShare,
    required this.onOpenPasteJson,
  });

  final PreferenceProfile profile;
  final VoidCallback onOpenShare;
  final VoidCallback onOpenPasteJson;

  @override
  Widget build(BuildContext context) {
    final sentiment = ChipSentimentColors.of(context);
    final remaining =
        (PreferenceDecoder.clearPatternThreshold - profile.ratedCount).clamp(
          1,
          PreferenceDecoder.clearPatternThreshold,
        );
    final badgeText = profile.hasClearPattern
        ? 'Clear Pattern'
        : 'Early Signal · Rate $remaining more';
    final badgeBg = profile.hasClearPattern
        ? sentiment.likedBackground
        : sentiment.maybeBackground;
    final badgeFg = profile.hasClearPattern
        ? sentiment.likedForeground
        : sentiment.maybeForeground;

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                profile.hasClearPattern
                    ? Icons.verified_outlined
                    : Icons.insights_outlined,
                size: 16,
                color: badgeFg,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  badgeText,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: badgeFg, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            FilledButton.icon(
              onPressed: onOpenShare,
              icon: const Icon(Icons.share_outlined, size: 18),
              label: const Text('Share / Export'),
            ),
            OutlinedButton.icon(
              onPressed: onOpenPasteJson,
              icon: const Icon(Icons.content_paste_go_outlined, size: 18),
              label: const Text('Paste JSON'),
            ),
          ],
        ),
      ],
    );
  }
}

class _TrackRankingsCard extends StatelessWidget {
  const _TrackRankingsCard({required this.profile});

  final PreferenceProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Top Track Rankings',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${profile.ratedCount} of ${profile.totalCount} roles rated',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < profile.trackRankings.length; i++) ...<Widget>[
              _TrackRankingRow(rank: i + 1, ranking: profile.trackRankings[i]),
              if (i < profile.trackRankings.length - 1)
                const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _TrackRankingRow extends StatelessWidget {
  const _TrackRankingRow({required this.rank, required this.ranking});

  final int rank;
  final TrackRanking ranking;

  double _barValue() {
    if (ranking.ratedCount == 0) return 0.0;
    return ((ranking.score + 1.5) / 4.0).clamp(0.05, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sentiment = ChipSentimentColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            SizedBox(
              width: 28,
              child: Text(
                '#$rank',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: Text(
                ranking.track.displayName,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            _CountChip(
              label: '${ranking.wouldTryCount} Would try',
              background: sentiment.likedBackground,
              foreground: sentiment.likedForeground,
            ),
            _CountChip(
              label: '${ranking.maybeCount} Maybe',
              background: sentiment.maybeBackground,
              foreground: sentiment.maybeForeground,
            ),
            _CountChip(
              label: '${ranking.hardNoCount} Hard no',
              background: sentiment.dislikedBackground,
              foreground: sentiment.dislikedForeground,
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: _barValue(), minHeight: 6),
        ),
      ],
    );
  }
}

class _CountChip extends StatelessWidget {
  const _CountChip({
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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

class _FiveAxisDecoderCard extends StatelessWidget {
  const _FiveAxisDecoderCard({required this.axisScores});

  final Map<PreferenceAxis, double> axisScores;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Five-Axis Preference Decoder',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < PreferenceAxis.values.length; i++) ...<Widget>[
              _AxisSpectrumRow(
                axis: PreferenceAxis.values[i],
                score: (axisScores[PreferenceAxis.values[i]] ?? 0.5).clamp(
                  0.0,
                  1.0,
                ),
              ),
              if (i < PreferenceAxis.values.length - 1)
                const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}

class _AxisSpectrumRow extends StatelessWidget {
  const _AxisSpectrumRow({required this.axis, required this.score});

  final PreferenceAxis axis;
  final double score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pct = (score * 100).round();
    return Semantics(
      label:
          '${axis.title}: $pct percent from ${axis.lowPoleLabel} toward ${axis.highPoleLabel}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            axis.title,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, constraints) {
              const indicatorSize = 14.0;
              final usableWidth = (constraints.maxWidth - indicatorSize).clamp(
                0.0,
                double.infinity,
              );
              final leftOffset = usableWidth * score;
              return SizedBox(
                height: 20,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: <Widget>[
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    Positioned(
                      left: constraints.maxWidth / 2 - 1,
                      child: Container(
                        width: 2,
                        height: 12,
                        color: scheme.outlineVariant,
                      ),
                    ),
                    Positioned(
                      left: leftOffset,
                      child: Container(
                        width: indicatorSize,
                        height: indicatorSize,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: scheme.surface, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  axis.lowPoleLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  axis.highPoleLabel,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GuardrailsCard extends StatelessWidget {
  const _GuardrailsCard({required this.guardrails});

  final Map<RejectionReason, List<String>> guardrails;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sentiment = ChipSentimentColors.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Guardrails & Dealbreakers',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            if (guardrails.isEmpty)
              Text(
                'No dealbreaker guardrails flagged yet. Tag reasons like Hours / intensity, Travel / shifts, or Location on Maybe or Hard no roles to surface them here.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (final entry in guardrails.entries) ...<Widget>[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: sentiment.dislikedBackground,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entry.key.label,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: sentiment.dislikedForeground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.value.join(', '),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: sentiment.dislikedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}

class _ResumeTranslatorCard extends StatefulWidget {
  const _ResumeTranslatorCard({required this.controller});

  final AppController controller;

  @override
  State<_ResumeTranslatorCard> createState() => _ResumeTranslatorCardState();
}

class _ResumeTranslatorCardState extends State<_ResumeTranslatorCard> {
  final TextEditingController _bulletController = TextEditingController();
  final FocusNode _bulletFocusNode = FocusNode();
  int _selectedIndex = 0;
  String? _syncedTemplateId;

  @override
  void dispose() {
    _bulletController.dispose();
    _bulletFocusNode.dispose();
    super.dispose();
  }

  void _syncBulletText(
    ResumeTemplate template,
    String effectiveText,
    bool isReadOnly,
  ) {
    final switched = _syncedTemplateId != template.id;
    final shouldSync =
        switched ||
        isReadOnly ||
        (!_bulletFocusNode.hasFocus && _bulletController.text != effectiveText);
    if (shouldSync && _bulletController.text != effectiveText) {
      _bulletController.value = TextEditingValue(
        text: effectiveText,
        selection: TextSelection.collapsed(offset: effectiveText.length),
      );
    }
    _syncedTemplateId = template.id;
  }

  Future<void> _copyBullet(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('Resume bullet copied to clipboard')),
      );
    } catch (_) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Copy Resume Bullet'),
          content: SelectableText(text),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final templates = widget.controller.catalog.resumeTemplates;
    if (templates.isEmpty) return const SizedBox.shrink();

    final index = _selectedIndex.clamp(0, templates.length - 1);
    final selected = templates[index];
    final isReadOnly = widget.controller.isViewingSnapshot;
    final effectiveText = widget.controller.resumeTextFor(selected);
    _syncBulletText(selected, effectiveText, isReadOnly);

    final theme = Theme.of(context);
    final prompts = widget.controller.catalog.alumniChatPrompts;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Resume Bullet Translator',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final chipTextMaxWidth = (constraints.maxWidth - 68).clamp(
                  120.0,
                  double.infinity,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: <Widget>[
                        for (var i = 0; i < templates.length; i++)
                          ChoiceChip(
                            label: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: chipTextMaxWidth,
                              ),
                              child: Text(
                                templates[i].trackAngle,
                                softWrap: true,
                              ),
                            ),
                            selected: index == i,
                            onSelected: (_) =>
                                setState(() => _selectedIndex = i),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Skills to highlight',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: <Widget>[
                        for (final skill in selected.skillsToHighlight)
                          Chip(
                            label: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: chipTextMaxWidth,
                              ),
                              child: Text(skill, softWrap: true),
                            ),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bulletController,
              focusNode: _bulletFocusNode,
              readOnly: isReadOnly,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Editable resume bullet',
              ),
              onChanged: isReadOnly
                  ? null
                  : (value) =>
                        widget.controller.setResumeEdit(selected.id, value),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton.tonalIcon(
                  onPressed: () => _copyBullet(_bulletController.text),
                  icon: const Icon(Icons.copy_outlined, size: 18),
                  label: const Text('Copy Bullet'),
                ),
                if (!isReadOnly && effectiveText != selected.defaultBullet)
                  TextButton(
                    onPressed: () {
                      widget.controller.setResumeEdit(selected.id, '');
                    },
                    child: const Text('Reset Default'),
                  ),
              ],
            ),
            const Divider(height: 28),
            _AlumniChatPromptsSection(prompts: prompts),
          ],
        ),
      ),
    );
  }
}

class _AlumniChatPromptsSection extends StatelessWidget {
  const _AlumniChatPromptsSection({required this.prompts});

  final List<String> prompts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '15-Minute Alumni Chat Prompts',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < prompts.length; i++) ...<Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${i + 1}.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(prompts[i], style: theme.textTheme.bodyMedium),
              ),
            ],
          ),
          if (i < prompts.length - 1) const SizedBox(height: 6),
        ],
      ],
    );
  }
}
