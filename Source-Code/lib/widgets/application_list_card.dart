import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../theme/stepora_theme.dart';
import 'application_detail_sheet.dart';

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatShortDate(DateTime date) {
  return '${_months[date.month - 1]} ${date.day}';
}

String formatDueLabel(DateTime? dueDate, {required bool isCompleted}) {
  if (dueDate == null) return 'No due date';

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dueDate.year, dueDate.month, dueDate.day);
  final daysDiff = target.difference(today).inDays;

  if (isCompleted) return 'Due ${formatShortDate(dueDate)}';
  if (daysDiff < 0) return 'Overdue (${formatShortDate(dueDate)})';
  if (daysDiff == 0) return 'Due today';
  if (daysDiff == 1) return 'Due tomorrow';
  return 'Due ${formatShortDate(dueDate)}';
}

bool isDueUrgent(ApplicationRecord record) {
  if (record.status == ApplicationStatus.completed || record.dueDate == null) {
    return false;
  }
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(
    record.dueDate!.year,
    record.dueDate!.month,
    record.dueDate!.day,
  );
  return target.difference(today).inDays <= 1;
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
  });

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final palette = context.statusPalette;
    final accent = palette.accentFor(status);
    final surface = palette.surfaceFor(status);

    return Semantics(
      label: 'Status: ${status.label} (${status.shortDescription})',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: accent.withValues(alpha: 0.38)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(status.icon, size: 14, color: accent),
            const SizedBox(width: 5),
            Text(
              status.label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Process record card making application name, status, next step, due date, and actions scannable.
class ApplicationListCard extends StatelessWidget {
  const ApplicationListCard({
    super.key,
    required this.record,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final ApplicationRecord record;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;
    final statusAccent = palette.accentFor(record.status);
    final statusSurface = palette.surfaceFor(record.status);
    final urgent = isDueUrgent(record);
    final dueLabel = formatDueLabel(
      record.dueDate,
      isCompleted: record.status == ApplicationStatus.completed,
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Calm left status indicator stripe for instant visual scanning.
              Container(
                width: 4,
                color: statusAccent.withValues(alpha: 0.85),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Application name & Status badge.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  record.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.15,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${record.organization} • ${record.category}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          StatusBadge(status: record.status),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // 2. Next step highlight strip.
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: statusSurface.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: statusAccent.withValues(alpha: 0.16),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NEXT STEP',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: statusAccent,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 14,
                                    color: statusAccent,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    record.nextStep,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w500,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 3. Due date & quiet metadata row.
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: urgent
                                    ? palette.needsAttentionSurface
                                    : theme.colorScheme.surfaceContainerHighest
                                        .withValues(alpha: 0.55),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: urgent
                                      ? palette.needsAttentionAccent
                                          .withValues(alpha: 0.35)
                                      : theme.colorScheme.outlineVariant
                                          .withValues(alpha: 0.5),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    urgent
                                        ? Icons.warning_amber_rounded
                                        : Icons.calendar_today_outlined,
                                    size: 13,
                                    color: urgent
                                        ? palette.needsAttentionAccent
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    dueLabel,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: urgent
                                          ? palette.needsAttentionAccent
                                          : theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (record.documents.isNotEmpty) ...[
                                  Icon(
                                    Icons.checklist_rounded,
                                    size: 14,
                                    color: record.readyDocumentsCount ==
                                            record.documents.length
                                        ? palette.completedAccent
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${record.readyDocumentsCount}/${record.documents.length}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: record.readyDocumentsCount ==
                                              record.documents.length
                                          ? palette.completedAccent
                                          : theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                if (record.comments.isNotEmpty) ...[
                                  Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 13,
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${record.comments.length}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Text(
                                  'Updated ${formatRelativeTime(record.updatedAt)}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // 4. Clear, uncluttered record actions: View, Edit, Delete.
                      const SizedBox(height: 12),
                      Divider(
                        height: 1,
                        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Semantics(
                            button: true,
                            label: 'View ${record.title}',
                            child: TextButton.icon(
                              onPressed: onTap,
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: const Size(0, 36),
                                foregroundColor: palette.totalAccent,
                              ),
                              icon: const Icon(Icons.visibility_outlined, size: 16),
                              label: const Text('View'),
                            ),
                          ),
                          if (onEdit != null) ...[
                            const SizedBox(width: 4),
                            Semantics(
                              button: true,
                              label: 'Edit ${record.title}',
                              child: TextButton.icon(
                                onPressed: onEdit,
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  minimumSize: const Size(0, 36),
                                  foregroundColor: palette.inProgressAccent,
                                ),
                                icon: const Icon(Icons.edit_outlined, size: 16),
                                label: const Text('Edit'),
                              ),
                            ),
                          ],
                          const Spacer(),
                          if (onDelete != null)
                            Semantics(
                              button: true,
                              label: 'Delete ${record.title}',
                              child: TextButton.icon(
                                onPressed: onDelete,
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  minimumSize: const Size(0, 36),
                                  foregroundColor: theme.colorScheme.error,
                                ),
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 16,
                                ),
                                label: const Text('Delete'),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
