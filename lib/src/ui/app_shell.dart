/// Top-level application widget and responsive navigation shell.
library;

import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../storage/browser_actions.dart';
import 'plan_tab.dart';
import 'profile_tab.dart';
import 'search_tab.dart';
import 'share_sheets.dart';
import 'taste_tab.dart';
import 'theme.dart';
import 'ui_actions.dart';

/// Root Material 3 application configured via explicit dependency injection.
class JobFinderApp extends StatelessWidget {
  const JobFinderApp({
    super.key,
    required this.controller,
    required this.browserActions,
    this.themeMode = ThemeMode.system,
    this.copyToClipboard,
    this.launchExternalUrl,
  });

  final AppController controller;
  final BrowserActions browserActions;
  final ThemeMode themeMode;
  final ClipboardWriter? copyToClipboard;
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Physics Job Explorer',
      debugShowCheckedModeBanner: false,
      theme: buildJobFinderTheme(brightness: Brightness.light),
      darkTheme: buildJobFinderTheme(brightness: Brightness.dark),
      themeMode: themeMode,
      home: AppShell(
        controller: controller,
        browserActions: browserActions,
        copyToClipboard: copyToClipboard,
        launchExternalUrl: launchExternalUrl,
      ),
    );
  }
}

/// Responsive shell hosting `TasteTab`, `ProfileTab`, `SearchTab`, `PlanTab`, and banners.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.controller,
    required this.browserActions,
    this.copyToClipboard,
    this.launchExternalUrl,
  });

  final AppController controller;
  final BrowserActions browserActions;
  final ClipboardWriter? copyToClipboard;
  final ExternalUrlLauncher? launchExternalUrl;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const double _wideBreakpoint = 720;

  int _selectedIndex = 0;
  bool _bundleDialogOpen = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onControllerChanged());
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybeShowStatusNotice();
      _maybeOpenBundlePrompt();
    });
  }

  void _maybeShowStatusNotice() {
    final notice = widget.controller.statusNotice;
    if (notice == null) return;
    widget.controller.clearStatusNotice();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(notice)));
  }

  void _maybeOpenBundlePrompt() {
    if (_bundleDialogOpen) return;
    if (widget.controller.viewMode != AppViewMode.bundleImportPrompt) return;
    if (widget.controller.pendingBundle == null) return;
    _bundleDialogOpen = true;
    showBundleImportDialog(context, controller: widget.controller).whenComplete(
      () {
        _bundleDialogOpen = false;
      },
    );
  }

  void _openShareSheet() {
    showShareExportSheet(
      context,
      controller: widget.controller,
      browserActions: widget.browserActions,
      copyToClipboard: widget.copyToClipboard,
    );
  }

  void _openPasteDialog() {
    showPasteJsonDialog(context, controller: widget.controller);
  }

  void _openPlanTab() {
    setState(() => _selectedIndex = 3);
  }

  Widget _buildActiveTab() {
    return switch (_selectedIndex) {
      0 => TasteTab(controller: widget.controller),
      1 => ProfileTab(
        controller: widget.controller,
        onOpenShare: _openShareSheet,
        onOpenPasteJson: _openPasteDialog,
      ),
      2 => SearchTab(
        controller: widget.controller,
        onOpenPlan: _openPlanTab,
        launchExternalUrl: widget.launchExternalUrl,
      ),
      _ => PlanTab(
        controller: widget.controller,
        copyToClipboard: widget.copyToClipboard,
        launchExternalUrl: widget.launchExternalUrl,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= _wideBreakpoint;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Physics Job Explorer'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Paste JSON',
                icon: const Icon(Icons.content_paste_go_outlined),
                onPressed: _openPasteDialog,
              ),
              IconButton(
                tooltip: 'Share / Export',
                icon: const Icon(Icons.ios_share_outlined),
                onPressed: _openShareSheet,
              ),
            ],
          ),
          body: SafeArea(
            child: ListenableBuilder(
              listenable: widget.controller,
              builder: (context, _) {
                if (!widget.controller.isInitialized) {
                  return const Center(child: CircularProgressIndicator());
                }
                final content = Column(
                  children: <Widget>[
                    StorageHealthBanner(
                      controller: widget.controller,
                      browserActions: widget.browserActions,
                    ),
                    SnapshotViewerBanner(
                      controller: widget.controller,
                      copyToClipboard: widget.copyToClipboard,
                    ),
                    Expanded(child: _buildActiveTab()),
                  ],
                );
                if (!isWide) return content;
                return Row(
                  children: <Widget>[
                    NavigationRail(
                      selectedIndex: _selectedIndex,
                      labelType: NavigationRailLabelType.all,
                      onDestinationSelected: (idx) {
                        setState(() => _selectedIndex = idx);
                      },
                      destinations: const <NavigationRailDestination>[
                        NavigationRailDestination(
                          icon: Icon(Icons.style_outlined),
                          selectedIcon: Icon(Icons.style),
                          label: Text('Taste'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.insights_outlined),
                          selectedIcon: Icon(Icons.insights),
                          label: Text('Profile'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.travel_explore_outlined),
                          selectedIcon: Icon(Icons.travel_explore),
                          label: Text('Search'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.checklist_outlined),
                          selectedIcon: Icon(Icons.checklist),
                          label: Text('Plan'),
                        ),
                      ],
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: content),
                  ],
                );
              },
            ),
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: (idx) {
                    setState(() => _selectedIndex = idx);
                  },
                  destinations: const <NavigationDestination>[
                    NavigationDestination(
                      icon: Icon(Icons.style_outlined),
                      selectedIcon: Icon(Icons.style),
                      label: 'Taste',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.insights_outlined),
                      selectedIcon: Icon(Icons.insights),
                      label: 'Profile',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.travel_explore_outlined),
                      selectedIcon: Icon(Icons.travel_explore),
                      label: 'Search',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.checklist_outlined),
                      selectedIcon: Icon(Icons.checklist),
                      label: 'Plan',
                    ),
                  ],
                ),
        );
      },
    );
  }
}
