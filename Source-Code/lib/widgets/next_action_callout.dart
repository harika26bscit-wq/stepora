import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../theme/stepora_theme.dart';
import '../utils/date_formatters.dart';

/// Shared highlight widget showing each application's next action from saved process data.
class NextActionCallout extends StatelessWidget {
  const NextActionCallout({
    super.key,
    required this.record,
    this.compact = false,
  });

  final ApplicationRecord record;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;
    final isCompleted = record.status == ApplicationStatus.completed;
    final isAttention = record.status == ApplicationStatus.needsAttention;
    final urgency = deadlineUrgencyFor(record);
    final urgent =
        urgency == DeadlineUrgency.overdue || urgency == DeadlineUrgency.today;

    final accent = isCompleted
        ? palette.completedAccent
        : (isAttention || urgent
            ? palette.needsAttentionAccent
            : palette.inProgressAccent);
    final surface = isCompleted
        ? palette.completedSurface
        : (isAttention || urgent
            ? palette.needsAttentionSurface
            : palette.inProgressSurface);

    final label = isCompleted
        ? 'STATUS SUMMARY'
        : (isAttention || urgent ? 'NEXT ACTION · PRIORITY' : 'NEXT ACTION');
    final icon = isCompleted
        ? Icons.check_circle_outline_rounded
        : (isAttention || urgent
            ? Icons.warning_amber_rounded
            : Icons.arrow_circle_right_outlined);

    final actionText = record.recommendedNextAction;
    final contextText = record.nextActionContext;

    return Semantics(
      label: '$label: $actionText. $contextText.',
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 12 : 16,
          vertical: compact ? 10 : 14,
        ),
        decoration: BoxDecoration(
          color: surface.withValues(alpha: compact ? 0.65 : 0.85),
          borderRadius: BorderRadius.circular(compact ? 12 : 16),
          border: Border.all(
            color: accent.withValues(alpha: compact ? 0.25 : 0.35),
            width: compact ? 1.0 : 1.3,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: compact ? 14 : 16, color: accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      fontSize: compact ? 10 : 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (!compact && record.dueDate != null)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        deadlineUrgencyFor(record).icon,
                        size: 13,
                        color: urgent ? palette.needsAttentionAccent : accent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        formatDueBadgeText(
                          record.dueDate,
                          isCompleted: isCompleted,
                        ),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: urgent ? palette.needsAttentionAccent : accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            SizedBox(height: compact ? 5 : 8),
            Text(
              actionText,
              style: (compact
                      ? theme.textTheme.bodyMedium
                      : theme.textTheme.titleMedium)
                  ?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
                height: 1.3,
              ),
              maxLines: compact ? 2 : 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              contextText,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
                height: 1.3,
              ),
              maxLines: compact ? 1 : 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
