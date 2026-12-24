import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../theme/stepora_theme.dart';

/// Displays clear, calm summary cards for Total, In Progress, Completed, and Needs Attention.
class SummaryCardsGrid extends StatelessWidget {
  const SummaryCardsGrid({
    super.key,
    required this.total,
    required this.inProgress,
    required this.completed,
    required this.needsAttention,
    required this.onSelectFilter,
  });

  final int total;
  final int inProgress;
  final int completed;
  final int needsAttention;
  final ValueChanged<ApplicationStatus?> onSelectFilter;

  @override
  Widget build(BuildContext context) {
    final palette = context.statusPalette;

    final cards = [
      _SummaryCardData(
        label: 'Total',
        subtitle: 'All applications',
        count: total,
        icon: Icons.layers_outlined,
        accent: palette.totalAccent,
        surface: palette.totalSurface,
        filter: null,
      ),
      _SummaryCardData(
        label: 'In Progress',
        subtitle: 'Active right now',
        count: inProgress,
        icon: Icons.timelapse_rounded,
        accent: palette.inProgressAccent,
        surface: palette.inProgressSurface,
        filter: ApplicationStatus.inProgress,
      ),
      _SummaryCardData(
        label: 'Completed',
        subtitle: 'Finished & saved',
        count: completed,
        icon: Icons.check_circle_outline_rounded,
        accent: palette.completedAccent,
        surface: palette.completedSurface,
        filter: ApplicationStatus.completed,
      ),
      _SummaryCardData(
        label: 'Needs Attention',
        subtitle: 'Action required',
        count: needsAttention,
        icon: ApplicationStatus.needsAttention.icon,
        accent: palette.needsAttentionAccent,
        surface: palette.needsAttentionSurface,
        filter: ApplicationStatus.needsAttention,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        const spacing = 14.0;
        if (isWide) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < cards.length; i++) ...[
                  Expanded(
                    child: _SummaryMetricCard(
                      data: cards[i],
                      onTap: () => onSelectFilter(cards[i].filter),
                    ),
                  ),
                  if (i < cards.length - 1) const SizedBox(width: spacing),
                ],
              ],
            ),
          );
        }

        return Column(
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _SummaryMetricCard(
                      data: cards[0],
                      onTap: () => onSelectFilter(cards[0].filter),
                    ),
                  ),
                  const SizedBox(width: spacing),
                  Expanded(
                    child: _SummaryMetricCard(
                      data: cards[1],
                      onTap: () => onSelectFilter(cards[1].filter),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: spacing),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _SummaryMetricCard(
                      data: cards[2],
                      onTap: () => onSelectFilter(cards[2].filter),
                    ),
                  ),
                  const SizedBox(width: spacing),
                  Expanded(
                    child: _SummaryMetricCard(
                      data: cards[3],
                      onTap: () => onSelectFilter(cards[3].filter),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryCardData {
  const _SummaryCardData({
    required this.label,
    required this.subtitle,
    required this.count,
    required this.icon,
    required this.accent,
    required this.surface,
    required this.filter,
  });

  final String label;
  final String subtitle;
  final int count;
  final IconData icon;
  final Color accent;
  final Color surface;
  final ApplicationStatus? filter;
}

class _SummaryMetricCard extends StatelessWidget {
  const _SummaryMetricCard({
    required this.data,
    required this.onTap,
  });

  final _SummaryCardData data;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor = data.accent.withValues(alpha: 0.24);

    return Material(
      color: data.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: data.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      data.icon,
                      size: 20,
                      color: data.accent,
                    ),
                  ),
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: 16,
                    color: data.accent.withValues(alpha: 0.7),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '${data.count}',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                data.label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: data.accent,
                  height: 1.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Text(
                data.subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.25,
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
