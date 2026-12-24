import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../state/stepora_controller.dart';
import '../theme/stepora_theme.dart';
import '../utils/date_formatters.dart';
import 'applications_screen.dart';
import 'dashboard_screen.dart';
import 'deadlines_screen.dart';
import 'settings_screen.dart';

/// Responsive primary navigation shell: bottom NavigationBar on small screens, NavigationRail on wide screens.
class HomeShell extends StatelessWidget {
  const HomeShell({
    super.key,
    required this.controller,
  });

  final SteporaController controller;

  int _urgentDeadlineCount() {
    return controller.records.where((r) {
      if (r.status == ApplicationStatus.completed || r.dueDate == null) {
        return false;
      }
      return daysUntilDue(r.dueDate)! <= 0;
    }).length;
  }

  Widget _iconWithOptionalBadge({
    required IconData icon,
    required int count,
    required Color badgeColor,
    required String semanticLabel,
  }) {
    if (count <= 0) return Icon(icon);
    return Badge.count(
      count: count,
      backgroundColor: badgeColor,
      child: Semantics(
        label: '$semanticLabel ($count urgent)',
        child: Icon(icon),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final screens = [
          DashboardScreen(controller: controller),
          ApplicationsScreen(controller: controller),
          DeadlinesScreen(controller: controller),
          SettingsScreen(controller: controller),
        ];

        final urgentDeadlines = _urgentDeadlineCount();
        final activeIndex =
            controller.selectedTabIndex.clamp(0, screens.length - 1);

        final destinations = [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
            tooltip: 'Overview dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder_rounded),
            label: 'Records',
            tooltip: 'All applications & records',
          ),
          NavigationDestination(
            icon: _iconWithOptionalBadge(
              icon: Icons.event_note_outlined,
              count: urgentDeadlines,
              badgeColor: palette.needsAttentionAccent,
              semanticLabel: 'Deadlines',
            ),
            selectedIcon: _iconWithOptionalBadge(
              icon: Icons.event_note_rounded,
              count: urgentDeadlines,
              badgeColor: palette.needsAttentionAccent,
              semanticLabel: 'Deadlines',
            ),
            label: 'Deadlines',
            tooltip: 'Upcoming & overdue deadlines',
          ),
          const NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
            tooltip: 'Theme and saved data settings',
          ),
        ];

        return LayoutBuilder(
          builder: (context, constraints) {
            final useRail = constraints.maxWidth >= 840;
            final content = SafeArea(
              child: IndexedStack(
                index: activeIndex,
                children: screens,
              ),
            );

            if (useRail) {
              return Scaffold(
                body: Row(
                  children: [
                    NavigationRail(
                      selectedIndex: activeIndex,
                      onDestinationSelected: controller.setTab,
                      extended: constraints.maxWidth >= 1120,
                      minWidth: 80,
                      backgroundColor: theme.navigationBarTheme.backgroundColor,
                      indicatorColor: theme.navigationBarTheme.indicatorColor,
                      leading: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 16, 12, 20),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: palette.totalSurface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.stairs_rounded,
                                size: 20,
                                color: palette.totalAccent,
                              ),
                            ),
                            if (constraints.maxWidth >= 1120) ...[
                              const SizedBox(width: 10),
                              Text(
                                'Stepora',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      destinations: [
                        const NavigationRailDestination(
                          icon: Icon(Icons.dashboard_outlined),
                          selectedIcon: Icon(Icons.dashboard_rounded),
                          label: Text('Dashboard'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.folder_outlined),
                          selectedIcon: Icon(Icons.folder_rounded),
                          label: Text('Records'),
                        ),
                        NavigationRailDestination(
                          icon: _iconWithOptionalBadge(
                            icon: Icons.event_note_outlined,
                            count: urgentDeadlines,
                            badgeColor: palette.needsAttentionAccent,
                            semanticLabel: 'Deadlines',
                          ),
                          selectedIcon: _iconWithOptionalBadge(
                            icon: Icons.event_note_rounded,
                            count: urgentDeadlines,
                            badgeColor: palette.needsAttentionAccent,
                            semanticLabel: 'Deadlines',
                          ),
                          label: const Text('Deadlines'),
                        ),
                        const NavigationRailDestination(
                          icon: Icon(Icons.settings_outlined),
                          selectedIcon: Icon(Icons.settings_rounded),
                          label: Text('Settings'),
                        ),
                      ],
                    ),
                    VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: theme.colorScheme.outlineVariant
                          .withValues(alpha: 0.6),
                    ),
                    Expanded(child: content),
                  ],
                ),
              );
            }

            return Scaffold(
              body: content,
              bottomNavigationBar: Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: theme.colorScheme.outlineVariant
                          .withValues(alpha: 0.6),
                    ),
                  ),
                ),
                child: NavigationBar(
                  selectedIndex: activeIndex,
                  onDestinationSelected: controller.setTab,
                  destinations: destinations,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
