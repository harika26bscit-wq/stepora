import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../theme/stepora_theme.dart';

/// Displays a clear current-status breakdown and grouped applications using existing records.
class StatusOverviewSection extends StatelessWidget {
  const StatusOverviewSection({
    super.key,
    required this.records,
    required this.onTapRecord,
    required this.onViewStatus,
  });

  final List<ApplicationRecord> records;
  final ValueChanged<ApplicationRecord> onTapRecord;
  final ValueChanged<ApplicationStatus> onViewStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;

    final activeRecords = _sortedByStatus(ApplicationStatus.inProgress);
    final completedRecords = _sortedByStatus(ApplicationStatus.completed);
    final attentionRecords = _sortedByStatus(ApplicationStatus.needsAttention);
    final total = records.length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Status Breakdown',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$total ${total == 1 ? 'record' : 'records'}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _SegmentedStatusBar(
              total: total,
              inProgress: activeRecords.length,
              completed: completedRecords.length,
              needsAttention: attentionRecords.length,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _LegendItem(
                  label: 'Active (In Progress)',
                  icon: ApplicationStatus.inProgress.icon,
                  count: activeRecords.length,
                  total: total,
                  color: palette.inProgressAccent,
                ),
                _LegendItem(
                  label: 'Completed',
                  icon: ApplicationStatus.completed.icon,
                  count: completedRecords.length,
                  total: total,
                  color: palette.completedAccent,
                ),
                _LegendItem(
                  label: 'Needs Attention',
                  icon: ApplicationStatus.needsAttention.icon,
                  count: attentionRecords.length,
                  total: total,
                  color: palette.needsAttentionAccent,
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 20),
            if (total == 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(
                  'No application records yet. Add an application to populate your status overview.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final buckets = [
                    _StatusGroupBucket(
                      title: 'Needs Attention',
                      status: ApplicationStatus.needsAttention,
                      records: attentionRecords,
                      emptyMessage: 'Everything looks on track.',
                      onTapRecord: onTapRecord,
                      onViewAll: () => onViewStatus(ApplicationStatus.needsAttention),
                    ),
                    _StatusGroupBucket(
                      title: 'Active',
                      status: ApplicationStatus.inProgress,
                      records: activeRecords,
                      emptyMessage: 'No active applications right now.',
                      onTapRecord: onTapRecord,
                      onViewAll: () => onViewStatus(ApplicationStatus.inProgress),
                    ),
                    _StatusGroupBucket(
                      title: 'Completed',
                      status: ApplicationStatus.completed,
                      records: completedRecords,
                      emptyMessage: 'No completed applications yet.',
                      onTapRecord: onTapRecord,
                      onViewAll: () => onViewStatus(ApplicationStatus.completed),
                    ),
                  ];

                  if (constraints.maxWidth >= 820) {
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (int i = 0; i < buckets.length; i++) ...[
                            Expanded(child: buckets[i]),
                            if (i < buckets.length - 1) const SizedBox(width: 14),
                          ],
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      for (int i = 0; i < buckets.length; i++) ...[
                        buckets[i],
                        if (i < buckets.length - 1) const SizedBox(height: 14),
                      ],
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  List<ApplicationRecord> _sortedByStatus(ApplicationStatus status) {
    final matching = records.where((r) => r.status == status).toList();
    matching.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return matching;
  }
}

class _SegmentedStatusBar extends StatelessWidget {
  const _SegmentedStatusBar({
    required this.total,
    required this.inProgress,
    required this.completed,
    required this.needsAttention,
  });

  final int total;
  final int inProgress;
  final int completed;
  final int needsAttention;

  @override
  Widget build(BuildContext context) {
    final palette = context.statusPalette;
    final emptyTrack = Theme.of(context).colorScheme.surfaceContainerHighest;

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: 12,
        child: total == 0
            ? ColoredBox(color: emptyTrack)
            : Row(
                children: [
                  if (inProgress > 0)
                    Expanded(
                      flex: inProgress,
                      child: ColoredBox(color: palette.inProgressAccent),
                    ),
                  if (completed > 0)
                    Expanded(
                      flex: completed,
                      child: ColoredBox(color: palette.completedAccent),
                    ),
                  if (needsAttention > 0)
                    Expanded(
                      flex: needsAttention,
                      child: ColoredBox(color: palette.needsAttentionAccent),
                    ),
                ],
              ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.label,
    required this.icon,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final IconData icon;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = total == 0 ? 0 : ((count / total) * 100).round();

    return Semantics(
      label: '$label: $count, $pct percent',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              '$label: $count ($pct%)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusGroupBucket extends StatelessWidget {
  const _StatusGroupBucket({
    required this.title,
    required this.status,
    required this.records,
    required this.emptyMessage,
    required this.onTapRecord,
    required this.onViewAll,
  });

  final String title;
  final ApplicationStatus status;
  final List<ApplicationRecord> records;
  final String emptyMessage;
  final ValueChanged<ApplicationRecord> onTapRecord;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;
    final accent = palette.accentFor(status);
    final surface = palette.surfaceFor(status);
    final visibleRecords = records.take(3).toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(status.icon, size: 17, color: accent),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: accent,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${records.length}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (visibleRecords.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                emptyMessage,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else ...[
            for (int i = 0; i < visibleRecords.length; i++) ...[
              _OverviewRecordTile(
                record: visibleRecords[i],
                onTap: () => onTapRecord(visibleRecords[i]),
              ),
              if (i < visibleRecords.length - 1) const SizedBox(height: 8),
            ],
            if (records.length > 3) ...[
              const SizedBox(height: 6),
              TextButton(
                onPressed: onViewAll,
                style: TextButton.styleFrom(
                  foregroundColor: accent,
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text('+ ${records.length - 3} more'),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _OverviewRecordTile extends StatelessWidget {
  const _OverviewRecordTile({
    required this.record,
    required this.onTap,
  });

  final ApplicationRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                record.title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                record.organization,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
