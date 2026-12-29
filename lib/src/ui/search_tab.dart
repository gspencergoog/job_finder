/// Search Companion tab: custom role intake, boards, hubs, and calendar.
library;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/models.dart';
import '../state/app_controller.dart';
import 'ui_actions.dart';

export 'ui_actions.dart'
    show ExternalUrlLauncher, launchSafeExternalUrl, parseSafeExternalUri;

/// Filter options for the Geographic Hubs directory.
enum _HubFilter {
  all('All'),
  westCoast('West Coast'),
  national('National');

  const _HubFilter(this.label);

  final String label;
}

/// Ordered categories for [SearchResource] items in [SearchTab].
const List<String> _resourceCategoryOrder = <String>[
  'Employer Directories',
  'Niche Job Boards',
  'Smart Boolean Queries',
];

/// Search Companion tab combining custom role intake, curated boards,
/// target employers to watch, geographic hubs, and the 2026-2027 hiring-wave calendar.
class SearchTab extends StatefulWidget {
  const SearchTab({
    super.key,
    required this.controller,
    this.onOpenPlan,
    this.launchExternalUrl,
  });

  /// Application state controller supplying catalog and custom roles.
  final AppController controller;

  /// Optional callback navigating to the 4th Action Plan tab.
  final VoidCallback? onOpenPlan;

  /// Optional external URL launcher override for tests.
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  _HubFilter _hubFilter = _HubFilter.all;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 880),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _CustomIntakeSection(
                    customRoles: controller.activeState.customRoles,
                    isReadOnly: controller.isViewingSnapshot,
                    onAddRolePressed: () => _openAddCustomRoleDialog(context),
                    launchExternalUrl: widget.launchExternalUrl,
                  ),
                  const SizedBox(height: 24),
                  _TargetEmployersSection(
                    employers: controller.catalog.targetEmployers,
                    launchExternalUrl: widget.launchExternalUrl,
                  ),
                  const SizedBox(height: 24),
                  _SearchResourcesSection(
                    resources: controller.catalog.searchResources,
                    launchExternalUrl: widget.launchExternalUrl,
                  ),
                  const SizedBox(height: 24),
                  _GeographicHubsSection(
                    hubs: controller.catalog.geographicHubs,
                    filter: _hubFilter,
                    onFilterChanged: (next) =>
                        setState(() => _hubFilter = next),
                  ),
                  const SizedBox(height: 24),
                  _HiringCalendarSection(
                    milestones: controller.catalog.hiringMilestones,
                    onOpenPlan: widget.onOpenPlan,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openAddCustomRoleDialog(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) =>
          _AddCustomRoleDialog(controller: widget.controller),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, color: colors.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(title, style: textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CustomIntakeSection extends StatelessWidget {
  const _CustomIntakeSection({
    required this.customRoles,
    required this.isReadOnly,
    required this.onAddRolePressed,
    this.launchExternalUrl,
  });

  final List<RoleEntry> customRoles;
  final bool isReadOnly;
  final VoidCallback onAddRolePressed;
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const _SectionHeader(
                  icon: Icons.add_business_outlined,
                  title: 'Custom Posting Intake',
                  subtitle: 'Add real job postings to rate in the deck and share via #b= bundles.',
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: isReadOnly ? null : onAddRolePressed,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Custom Role'),
                ),
              ],
            ),
            if (isReadOnly) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                'Snapshot viewer is read-only. Close or import the snapshot to add custom roles.',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 12),
            if (customRoles.isEmpty)
              Text(
                'No custom postings added yet.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: colors.onSurfaceVariant),
              )
            else
              Column(
                children: <Widget>[
                  for (final role in customRoles)
                    _CustomRoleTile(
                      role: role,
                      launchExternalUrl: launchExternalUrl,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _CustomRoleTile extends StatelessWidget {
  const _CustomRoleTile({required this.role, this.launchExternalUrl});

  final RoleEntry role;
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final locationLabel = role.location.isEmpty ? 'Unspecified' : role.location;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  '${role.title} — ${role.company}',
                  style: textTheme.titleSmall,
                ),
              ),
              if (role.portals.isNotEmpty)
                IconButton(
                  tooltip: 'Open posting',
                  icon: const Icon(Icons.open_in_new, size: 18),
                  onPressed: () => launchSafeExternalUrl(
                    role.portals.first.url,
                    launcher: launchExternalUrl,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: <Widget>[
              Chip(
                label: Text(role.track.displayName),
                visualDensity: VisualDensity.compact,
              ),
              Chip(
                label: Text(locationLabel),
                visualDensity: VisualDensity.compact,
              ),
              if (role.salaryRange.isNotEmpty)
                Chip(
                  label: Text(role.salaryRange),
                  visualDensity: VisualDensity.compact,
                ),
              if (role.isWestCoast)
                const Chip(
                  label: Text('West Coast'),
                  visualDensity: VisualDensity.compact,
                ),
              if (role.isDefenseOrClearance)
                const Chip(
                  label: Text('Defense / Clearance'),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddCustomRoleDialog extends StatefulWidget {
  const _AddCustomRoleDialog({required this.controller});

  final AppController controller;

  @override
  State<_AddCustomRoleDialog> createState() => _AddCustomRoleDialogState();
}

class _AddCustomRoleDialogState extends State<_AddCustomRoleDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _portalUrlController = TextEditingController();
  final TextEditingController _tradeoffController = TextEditingController();
  final List<TextEditingController> _dutyControllers = <TextEditingController>[
    TextEditingController(),
  ];

  CareerTrackId _selectedTrack = CareerTrackId.hardwareTest;
  bool _isWestCoast = false;
  bool _isDefenseOrClearance = false;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _salaryController.dispose();
    _portalUrlController.dispose();
    _tradeoffController.dispose();
    for (final c in _dutyControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Add Custom Role',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        TextFormField(
                          controller: _titleController,
                          maxLength: 120,
                          maxLengthEnforcement: MaxLengthEnforcement.none,
                          decoration: const InputDecoration(
                            labelText: 'Role Title *',
                            hintText: 'e.g. Optical Test Engineer',
                          ),
                          validator: (value) => _validateRequiredText(
                            value,
                            label: 'Role title',
                            maxChars: 120,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _companyController,
                          maxLength: 80,
                          maxLengthEnforcement: MaxLengthEnforcement.none,
                          decoration: const InputDecoration(
                            labelText: 'Company *',
                            hintText: 'e.g. Coherent',
                          ),
                          validator: (value) => _validateRequiredText(
                            value,
                            label: 'Company',
                            maxChars: 80,
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<CareerTrackId>(
                          initialValue: _selectedTrack,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Career Track *',
                          ),
                          items: <DropdownMenuItem<CareerTrackId>>[
                            for (final track in CareerTrackId.values)
                              DropdownMenuItem<CareerTrackId>(
                                value: track,
                                child: Text(
                                  track.displayName,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedTrack = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _locationController,
                          maxLength: 80,
                          maxLengthEnforcement: MaxLengthEnforcement.none,
                          decoration: const InputDecoration(
                            labelText: 'Location',
                            hintText: 'e.g. Santa Clara, CA',
                          ),
                          validator: (value) =>
                              _validateOptionalMaxLength(value, 'Location', 80),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _salaryController,
                          maxLength: 40,
                          maxLengthEnforcement: MaxLengthEnforcement.none,
                          decoration: const InputDecoration(
                            labelText: 'Estimated Salary (optional)',
                            hintText: 'e.g. \$80k-\$95k/yr (est.)',
                          ),
                          validator: (value) => _validateOptionalMaxLength(
                            value,
                            'Estimated salary',
                            40,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _portalUrlController,
                          decoration: const InputDecoration(
                            labelText: 'Posting URL (optional)',
                            hintText: 'https://example.com/jobs/123',
                          ),
                          validator: _validatePortalUrl,
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('West Coast location'),
                          value: _isWestCoast,
                          onChanged: (value) =>
                              setState(() => _isWestCoast = value),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Defense / ITAR / clearance'),
                          value: _isDefenseOrClearance,
                          onChanged: (value) =>
                              setState(() => _isDefenseOrClearance = value),
                        ),
                        const SizedBox(height: 8),
                        _DutyBulletsEditor(
                          controllers: _dutyControllers,
                          onAdd: _addDutyField,
                          onRemove: _removeDutyField,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _tradeoffController,
                          maxLength: 180,
                          maxLengthEnforcement: MaxLengthEnforcement.none,
                          decoration: const InputDecoration(
                            labelText: 'Honest Tradeoff (optional)',
                            hintText: 'e.g. On-site cleanroom shifts',
                          ),
                          validator: (value) => _validateOptionalMaxLength(
                            value,
                            'Tradeoff bullet',
                            180,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: <Widget>[
                  TextButton(
                    onPressed: _submitting
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: _submitting ? null : _submit,
                    child: const Text('Save Role'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _addDutyField() {
    if (_dutyControllers.length >= 6) return;
    setState(() => _dutyControllers.add(TextEditingController()));
  }

  void _removeDutyField(int index) {
    if (_dutyControllers.length <= 1) return;
    setState(() {
      final removed = _dutyControllers.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _submit() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) return;
    setState(() => _submitting = true);
    final duties = _dutyControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();
    await widget.controller.addCustomRole(
      title: _titleController.text,
      company: _companyController.text,
      location: _locationController.text,
      track: _selectedTrack,
      isWestCoast: _isWestCoast,
      isDefenseOrClearance: _isDefenseOrClearance,
      portalUrl: _portalUrlController.text,
      salaryRange: _salaryController.text,
      dutyBullets: duties,
      tradeoffBullet: _tradeoffController.text,
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }
}

class _DutyBulletsEditor extends StatelessWidget {
  const _DutyBulletsEditor({
    required this.controllers,
    required this.onAdd,
    required this.onRemove,
  });

  final List<TextEditingController> controllers;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            Text(
              'Typical Duties (up to 6)',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            TextButton.icon(
              onPressed: controllers.length < 6 ? onAdd : null,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Duty'),
            ),
          ],
        ),
        for (var i = 0; i < controllers.length; i++) ...<Widget>[
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: TextFormField(
                  controller: controllers[i],
                  maxLength: 180,
                  maxLengthEnforcement: MaxLengthEnforcement.none,
                  decoration: InputDecoration(
                    labelText: 'Duty Bullet ${i + 1}',
                    hintText: 'Concrete task from the posting',
                  ),
                  validator: (value) =>
                      _validateOptionalMaxLength(value, 'Duty bullet', 180),
                ),
              ),
              if (controllers.length > 1)
                IconButton(
                  tooltip: 'Remove duty',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => onRemove(i),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TargetEmployersSection extends StatelessWidget {
  const _TargetEmployersSection({
    required this.employers,
    this.launchExternalUrl,
  });

  final List<TargetEmployer> employers;
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _SectionHeader(
              icon: Icons.bookmark_added_outlined,
              title: 'Target Employers to Watch',
              subtitle: 'West Coast labs and hardware employers posting rolling winter and spring BS-level roles.',
            ),
            const SizedBox(height: 12),
            for (final employer in employers)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                title: Text(
                  '${employer.name} (${employer.location})',
                  style: textTheme.titleSmall,
                ),
                subtitle: Text(
                  employer.focus,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: () => launchSafeExternalUrl(
                  employer.boardUrl,
                  launcher: launchExternalUrl,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SearchResourcesSection extends StatelessWidget {
  const _SearchResourcesSection({
    required this.resources,
    this.launchExternalUrl,
  });

  final List<SearchResource> resources;
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  Widget build(BuildContext context) {
    final grouped = _groupResourcesByCategory(resources);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _SectionHeader(
              icon: Icons.travel_explore_outlined,
              title: 'Smart Board & Query Launcher',
              subtitle: 'Employer directories, physics-friendly boards, and pre-filled Boolean searches.',
            ),
            const SizedBox(height: 12),
            for (final entry in grouped.entries) ...<Widget>[
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 6),
                child: Text(
                  entry.key,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final item in entry.value)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  title: Text(item.title),
                  subtitle: Text(item.subtitle),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => launchSafeExternalUrl(
                    item.url,
                    launcher: launchExternalUrl,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GeographicHubsSection extends StatelessWidget {
  const _GeographicHubsSection({
    required this.hubs,
    required this.filter,
    required this.onFilterChanged,
  });

  final List<GeographicHub> hubs;
  final _HubFilter filter;
  final ValueChanged<_HubFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final visibleHubs = hubs.where((hub) => _matchesHubFilter(hub, filter));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _SectionHeader(
              icon: Icons.place_outlined,
              title: 'Geographic Hubs Directory',
              subtitle: 'Four West Coast corridors and six major national physics hiring centers.',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final option in _HubFilter.values)
                  ChoiceChip(
                    label: Text(option.label),
                    selected: filter == option,
                    onSelected: (_) => onFilterChanged(option),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 640 ? 2 : 1;
                final spacing = 12.0;
                final cardWidth =
                    (constraints.maxWidth - (spacing * (columns - 1))) /
                    columns;
                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: <Widget>[
                    for (final hub in visibleHubs)
                      SizedBox(
                        width: cardWidth,
                        child: _GeographicHubTile(hub: hub),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _GeographicHubTile extends StatelessWidget {
  const _GeographicHubTile({required this.hub});

  final GeographicHub hub;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text(hub.name, style: textTheme.titleSmall)),
              const SizedBox(width: 8),
              Chip(
                label: Text(hub.isWestCoast ? 'West Coast' : 'National'),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            hub.region,
            style: textTheme.labelMedium?.copyWith(color: colors.primary),
          ),
          const SizedBox(height: 6),
          Text(hub.strengths, style: textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _HiringCalendarSection extends StatelessWidget {
  const _HiringCalendarSection({required this.milestones, this.onOpenPlan});

  final List<HiringWaveMilestone> milestones;
  final VoidCallback? onOpenPlan;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const _SectionHeader(
              icon: Icons.calendar_month_outlined,
              title: 'Hiring-Wave Calendar',
              subtitle: 'Structured new-grad waves and monthly action checklist through June 2027.',
            ),
            if (onOpenPlan != null) ...<Widget>[
              const SizedBox(height: 12),
              FilledButton.tonalIcon(
                onPressed: onOpenPlan,
                icon: const Icon(Icons.checklist_outlined),
                label: const Text('Open Action Plan'),
              ),
            ],
            const SizedBox(height: 12),
            for (final milestone in milestones)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      milestone.timeframe,
                      style: textTheme.titleSmall?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(milestone.goal, style: textTheme.labelLarge),
                    const SizedBox(height: 4),
                    Text(milestone.actions, style: textTheme.bodySmall),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String? _validateRequiredText(
  String? value, {
  required String label,
  required int maxChars,
}) {
  final trimmed = (value ?? '').trim();
  if (trimmed.isEmpty) return '$label is required.';
  if (trimmed.length > maxChars) {
    return '$label must be $maxChars characters or fewer.';
  }
  return null;
}

String? _validateOptionalMaxLength(String? value, String label, int maxChars) {
  final trimmed = (value ?? '').trim();
  if (trimmed.length > maxChars) {
    return '$label must be $maxChars characters or fewer.';
  }
  return null;
}

String? _validatePortalUrl(String? value) {
  final trimmed = (value ?? '').trim();
  if (trimmed.isEmpty) return null;
  final uri = Uri.tryParse(trimmed);
  if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
    return 'Enter a valid http:// or https:// URL.';
  }
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') {
    return 'Only http:// and https:// URLs are allowed.';
  }
  return null;
}

Map<String, List<SearchResource>> _groupResourcesByCategory(
  List<SearchResource> resources,
) {
  final grouped = <String, List<SearchResource>>{
    for (final category in _resourceCategoryOrder) category: <SearchResource>[],
  };
  for (final resource in resources) {
    grouped
        .putIfAbsent(resource.category, () => <SearchResource>[])
        .add(resource);
  }
  grouped.removeWhere((_, items) => items.isEmpty);
  return grouped;
}

bool _matchesHubFilter(GeographicHub hub, _HubFilter filter) =>
    switch (filter) {
      _HubFilter.all => true,
      _HubFilter.westCoast => hub.isWestCoast,
      _HubFilter.national => !hub.isWestCoast,
    };
