import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../state/stepora_controller.dart';
import '../theme/stepora_theme.dart';
import '../utils/date_formatters.dart';
import '../widgets/application_detail_sheet.dart';
import '../widgets/application_form_dialog.dart';
import '../widgets/application_list_card.dart';
import '../widgets/stepora_empty_state.dart';

/// Dedicated screen grouping saved application deadlines by urgency and schedule.
class DeadlinesScreen extends StatelessWidget {
  const DeadlinesScreen({
    super.key,
    required this.controller,
  });

  final SteporaController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;

    final activeWithDates = controller.records
        .where((r) =>
            r.status != ApplicationStatus.completed && r.dueDate != null)
        .toList()
      ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));

    final overdueOrToday = activeWithDates
        .where((r) {
          final d = daysUntilDue(r.dueDate)!;
          return d <= 0;
        })
        .toList();

    final dueThisWeek = activeWithDates
        .where((r) {
          final d = daysUntilDue(r.dueDate)!;
          return d >= 1 && d <= 7;
        })
        .toList();

    final later = activeWithDates
        .where((r) => daysUntilDue(r.dueDate)! > 7)
        .toList();

    final noDeadline = controller.records
        .where((r) =>
            r.status != ApplicationStatus.completed && r.dueDate == null)
        .toList();

    final completed = controller.records
        .where((r) => r.status == ApplicationStatus.completed)
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Deadlines',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Upcoming and overdue application deadlines organized in chronological order.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              if (controller.records.isEmpty)
                SteporaEmptyState(
                  icon: Icons.event_available_outlined,
                  title: 'No deadlines to track yet',
                  message:
                      'Add a process with a deadline to see upcoming and overdue dates organized here.',
                  primaryActionLabel: 'Add Process',
                  primaryActionIcon: Icons.add_rounded,
                  onPrimaryAction: () => showApplicationFormDialog(
                    context: context,
                    controller: controller,
                  ),
                )
              else ...[
                _DeadlineGroupSection(
                  title: 'Overdue & Due Today',
                  icon: DeadlineUrgency.overdue.icon,
                  accent: palette.needsAttentionAccent,
                  records: overdueOrToday,
                  emptyMessage: 'No overdue or due-today deadlines right now.',
                  controller: controller,
                ),
                const SizedBox(height: 22),
                _DeadlineGroupSection(
                  title: 'Due This Week (Next 7 Days)',
                  icon: DeadlineUrgency.soon.icon,
                  accent: palette.inProgressAccent,
                  records: dueThisWeek,
                  emptyMessage: 'No deadlines arriving in the next 7 days.',
                  controller: controller,
                ),
                if (later.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _DeadlineGroupSection(
                    title: 'Later Deadlines',
                    icon: DeadlineUrgency.scheduled.icon,
                    accent: palette.totalAccent,
                    records: later,
                    emptyMessage: '',
                    controller: controller,
                  ),
                ],
                if (noDeadline.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _DeadlineGroupSection(
                    title: 'No Deadline Set',
                    icon: DeadlineUrgency.none.icon,
                    accent: theme.colorScheme.onSurfaceVariant,
                    records: noDeadline,
                    emptyMessage: '',
                    controller: controller,
                  ),
                ],
                if (completed.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _DeadlineGroupSection(
                    title: 'Completed Applications',
                    icon: DeadlineUrgency.completed.icon,
                    accent: palette.completedAccent,
                    records: completed,
                    emptyMessage: '',
                    controller: controller,
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DeadlineGroupSection extends StatelessWidget {
  const _DeadlineGroupSection({
    required this.title,
    required this.icon,
    required this.accent,
    required this.records,
    required this.emptyMessage,
    required this.controller,
  });

  final String title;
  final IconData icon;
  final Color accent;
  final List<ApplicationRecord> records;
  final String emptyMessage;
  final SteporaController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 19, color: accent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                '${records.length}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (records.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                emptyMessage,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          Column(
            children: [
              for (int i = 0; i < records.length; i++) ...[
                ApplicationListCard(
                  record: records[i],
                  onTap: () => showApplicationDetailSheet(
                    context: context,
                    controller: controller,
                    recordId: records[i].id,
                  ),
                ),
                if (i < records.length - 1) const SizedBox(height: 12),
              ],
            ],
          ),
      ],
    );
  }
}
