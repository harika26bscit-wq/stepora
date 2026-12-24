import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../theme/stepora_theme.dart';
import '../utils/date_formatters.dart';
import 'next_action_callout.dart';

bool isDueUrgent(ApplicationRecord record) {
  final tier = deadlineUrgencyFor(record);
  return tier == DeadlineUrgency.overdue || tier == DeadlineUrgency.today;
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
    final urgency = deadlineUrgencyFor(record);
    final isOverdueOrToday = urgency == DeadlineUrgency.overdue ||
        urgency == DeadlineUrgency.today;
    final isSoon = urgency == DeadlineUrgency.soon;
    final dueLabel = formatDueBadgeText(
      record.dueDate,
      isCompleted: record.status == ApplicationStatus.completed,
    );
    final dueAccent = isOverdueOrToday
        ? palette.needsAttentionAccent
        : (isSoon
            ? palette.inProgressAccent
            : theme.colorScheme.onSurfaceVariant);
    final dueSurface = isOverdueOrToday
        ? palette.needsAttentionSurface
        : (isSoon
            ? palette.inProgressSurface
            : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.55));
    final dueBorder = isOverdueOrToday
        ? palette.needsAttentionAccent.withValues(alpha: 0.38)
        : (isSoon
            ? palette.inProgressAccent.withValues(alpha: 0.32)
            : theme.colorScheme.outlineVariant.withValues(alpha: 0.5));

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

                      // 2. Highlighted next action derived from saved process info.
                      NextActionCallout(record: record, compact: true),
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
                                color: dueSurface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: dueBorder),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    urgency.icon,
                                    size: 13,
                                    color: dueAccent,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      dueLabel,
                                      style: theme.textTheme.labelSmall?.copyWith(
                                        fontWeight: isOverdueOrToday || isSoon
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: dueAccent,
                                      ),
                                      overflow: TextOverflow.ellipsis,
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
                                  'Updated: ${formatRelativeTime(record.updatedAt)}',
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
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          spacing: 4,
                          runSpacing: 2,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Wrap(
                              spacing: 2,
                              children: [
                                Semantics(
                                  button: true,
                                  label: 'View ${record.title}',
                                  child: TextButton.icon(
                                    onPressed: onTap,
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      minimumSize: const Size(0, 36),
                                      foregroundColor: palette.totalAccent,
                                    ),
                                    icon: const Icon(Icons.visibility_outlined, size: 15),
                                    label: const Text('View'),
                                  ),
                                ),
                                if (onEdit != null)
                                  Semantics(
                                    button: true,
                                    label: 'Edit ${record.title}',
                                    child: TextButton.icon(
                                      onPressed: onEdit,
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 4,
                                        ),
                                        minimumSize: const Size(0, 36),
                                        foregroundColor: palette.inProgressAccent,
                                      ),
                                      icon: const Icon(Icons.edit_outlined, size: 15),
                                      label: const Text('Edit'),
                                    ),
                                  ),
                              ],
                            ),
                            if (onDelete != null)
                              Semantics(
                                button: true,
                                label: 'Delete ${record.title}',
                                child: TextButton.icon(
                                  onPressed: onDelete,
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    minimumSize: const Size(0, 36),
                                    foregroundColor: theme.colorScheme.error,
                                  ),
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 15,
                                  ),
                                  label: const Text('Delete'),
                                ),
                              ),
                          ],
                        ),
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
