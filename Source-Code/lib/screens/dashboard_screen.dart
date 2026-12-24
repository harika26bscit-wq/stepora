import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../state/stepora_controller.dart';
import '../theme/stepora_theme.dart';
import '../utils/date_formatters.dart';
import '../widgets/application_detail_sheet.dart';
import '../widgets/application_form_dialog.dart';
import '../widgets/application_list_card.dart';
import '../widgets/dashboard_section_header.dart';
import '../widgets/status_overview_section.dart';
import '../widgets/stepora_empty_state.dart';
import '../widgets/summary_cards_grid.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
  });

  final SteporaController controller;

  static const double _sectionSpacing = 32.0;
  static const double _headerToContentSpacing = 14.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;
    final recent = controller.recentRecords;
    final attentionCount = controller.needsAttentionCount;
    final upcomingDeadlines = controller.records
        .where(isDeadlineUpcomingSoon)
        .toList()
      ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Page Header — clear page title, concise welcome message, primary CTA.
              LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxWidth < 560;
                  final titleBlock = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stepora Dashboard',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Welcome back! Here is a calm snapshot of your applications and next steps.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  );

                  final actions = Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => controller.openApplicationsWithFilter(null),
                        icon: const Icon(Icons.search_rounded, size: 18),
                        label: const Text('Search'),
                      ),
                      FilledButton.icon(
                        onPressed: () => showApplicationFormDialog(
                          context: context,
                          controller: controller,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Application'),
                      ),
                    ],
                  );

                  if (isCompact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        titleBlock,
                        const SizedBox(height: 16),
                        actions,
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: titleBlock),
                      const SizedBox(width: 20),
                      actions,
                    ],
                  );
                },
              ),
              const SizedBox(height: _sectionSpacing),

              // 2. Summary KPIs — highest-signal numbers first.
              const DashboardSectionHeader(
                title: 'At a Glance',
                subtitle: 'Tap any summary card to filter matching applications.',
              ),
              const SizedBox(height: _headerToContentSpacing),
              SummaryCardsGrid(
                total: controller.totalCount,
                inProgress: controller.inProgressCount,
                completed: controller.completedCount,
                needsAttention: attentionCount,
                onSelectFilter: controller.openApplicationsWithFilter,
              ),

              // Calm priority callout when records need follow-up.
              if (attentionCount > 0) ...[
                const SizedBox(height: 16),
                Material(
                  color: palette.needsAttentionSurface,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () => controller
                        .openApplicationsWithFilter(ApplicationStatus.needsAttention),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: palette.needsAttentionAccent.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            ApplicationStatus.needsAttention.icon,
                            size: 20,
                            color: palette.needsAttentionAccent,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              attentionCount == 1
                                  ? '1 application needs your attention.'
                                  : '$attentionCount applications need your attention.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Review',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: palette.needsAttentionAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: palette.needsAttentionAccent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: _sectionSpacing),

              // 3. Upcoming Deadlines section when active due dates are within 7 days / overdue.
              if (upcomingDeadlines.isNotEmpty) ...[
                DashboardSectionHeader(
                  title: 'Upcoming Deadlines',
                  subtitle:
                      'Overdue and active deadlines arriving within the next 7 days.',
                  trailing: TextButton(
                    onPressed: () => controller.setTab(2),
                    child: const Text('View all'),
                  ),
                ),
                const SizedBox(height: _headerToContentSpacing),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        for (int i = 0; i < upcomingDeadlines.length; i++) ...[
                          Builder(
                            builder: (context) {
                              final record = upcomingDeadlines[i];
                              final urgency = deadlineUrgencyFor(record);
                              final isHigh = urgency == DeadlineUrgency.overdue ||
                                  urgency == DeadlineUrgency.today;
                              final accent = isHigh
                                  ? palette.needsAttentionAccent
                                  : palette.inProgressAccent;
                              final surface = isHigh
                                  ? palette.needsAttentionSurface
                                  : palette.inProgressSurface;

                              return Material(
                                color: surface.withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(12),
                                child: InkWell(
                                  onTap: () => showApplicationDetailSheet(
                                    context: context,
                                    controller: controller,
                                    recordId: record.id,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: accent.withValues(alpha: 0.25),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          urgency.icon,
                                          size: 18,
                                          color: accent,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                record.title,
                                                style: theme
                                                    .textTheme.bodyMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                formatDueSummary(
                                                  record.dueDate,
                                                  isCompleted: false,
                                                ),
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  color: accent,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          urgency.badgeLabel,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: accent,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          size: 16,
                                          color: accent,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          if (i < upcomingDeadlines.length - 1)
                            const SizedBox(height: 10),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: _sectionSpacing),
              ],

              // 4. Current-Status Overview — consistent outer heading + card layout.
              const DashboardSectionHeader(
                title: 'Current-Status Overview',
                subtitle:
                    'Quickly see which applications are active, completed, or need attention.',
              ),
              const SizedBox(height: _headerToContentSpacing),
              StatusOverviewSection(
                records: controller.records,
                onTapRecord: (record) => showApplicationDetailSheet(
                  context: context,
                  controller: controller,
                  recordId: record.id,
                ),
                onViewStatus: controller.openApplicationsWithFilter,
              ),
              const SizedBox(height: _sectionSpacing),

              // 4. Recent Updates — unified heading, spacing, and card shape.
              DashboardSectionHeader(
                title: 'Recent Updates',
                subtitle: 'Select any record to update status or press Enter to post a comment.',
                trailing: TextButton(
                  onPressed: () => controller.openApplicationsWithFilter(null),
                  child: const Text('View all'),
                ),
              ),
              const SizedBox(height: _headerToContentSpacing),
              if (recent.isEmpty)
                SteporaEmptyState(
                  icon: Icons.rocket_launch_outlined,
                  title: 'No processes yet',
                  message:
                      'Add your first application or process to track status, upcoming deadlines, required documents, and your next action.',
                  primaryActionLabel: 'Add Process',
                  primaryActionIcon: Icons.add_rounded,
                  onPrimaryAction: () => showApplicationFormDialog(
                    context: context,
                    controller: controller,
                  ),
                  secondaryActionLabel: 'Restore sample data',
                  secondaryActionIcon: Icons.restore_rounded,
                  onSecondaryAction: controller.resetSampleData,
                )
              else
                Column(
                  children: [
                    for (int i = 0; i < recent.length; i++) ...[
                      ApplicationListCard(
                        record: recent[i],
                        onTap: () => showApplicationDetailSheet(
                          context: context,
                          controller: controller,
                          recordId: recent[i].id,
                        ),
                        onEdit: () => showApplicationFormDialog(
                          context: context,
                          controller: controller,
                          existing: recent[i],
                        ),
                        onDelete: () => confirmDeleteApplication(
                          context: context,
                          controller: controller,
                          record: recent[i],
                        ),
                      ),
                      if (i < recent.length - 1) const SizedBox(height: 12),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
