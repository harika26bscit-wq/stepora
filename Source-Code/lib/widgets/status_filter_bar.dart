import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../theme/stepora_theme.dart';

/// Prominent, responsive status filter bar for All, In Progress, Completed, and Needs Attention.
class StatusFilterBar extends StatelessWidget {
  const StatusFilterBar({
    super.key,
    required this.selectedFilter,
    required this.totalCount,
    required this.inProgressCount,
    required this.completedCount,
    required this.needsAttentionCount,
    required this.onSelect,
  });

  final ApplicationStatus? selectedFilter;
  final int totalCount;
  final int inProgressCount;
  final int completedCount;
  final int needsAttentionCount;
  final ValueChanged<ApplicationStatus?> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.statusPalette;

    final items = [
      _FilterItemData(
        label: 'All',
        icon: Icons.layers_outlined,
        count: totalCount,
        accent: palette.totalAccent,
        surface: palette.totalSurface,
        status: null,
      ),
      _FilterItemData(
        label: ApplicationStatus.inProgress.label,
        icon: ApplicationStatus.inProgress.icon,
        count: inProgressCount,
        accent: palette.inProgressAccent,
        surface: palette.inProgressSurface,
        status: ApplicationStatus.inProgress,
      ),
      _FilterItemData(
        label: ApplicationStatus.completed.label,
        icon: ApplicationStatus.completed.icon,
        count: completedCount,
        accent: palette.completedAccent,
        surface: palette.completedSurface,
        status: ApplicationStatus.completed,
      ),
      _FilterItemData(
        label: ApplicationStatus.needsAttention.label,
        icon: ApplicationStatus.needsAttention.icon,
        count: needsAttentionCount,
        accent: palette.needsAttentionAccent,
        surface: palette.needsAttentionSurface,
        status: ApplicationStatus.needsAttention,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final pills = [
          for (final item in items)
            _StatusFilterPill(
              data: item,
              selected: selectedFilter == item.status,
              onTap: () => onSelect(item.status),
            ),
        ];

        if (constraints.maxWidth >= 640) {
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: pills,
          );
        }

        // Single-row horizontally scrollable bar on compact phones.
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int i = 0; i < pills.length; i++) ...[
                pills[i],
                if (i < pills.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _FilterItemData {
  const _FilterItemData({
    required this.label,
    required this.icon,
    required this.count,
    required this.accent,
    required this.surface,
    required this.status,
  });

  final String label;
  final IconData icon;
  final int count;
  final Color accent;
  final Color surface;
  final ApplicationStatus? status;
}

class _StatusFilterPill extends StatelessWidget {
  const _StatusFilterPill({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  final _FilterItemData data;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selectedFg = isDark ? const Color(0xFF101318) : Colors.white;
    final fgColor = selected ? selectedFg : theme.colorScheme.onSurface;
    final iconColor = selected ? selectedFg : data.accent;
    final countBg = selected
        ? selectedFg.withValues(alpha: 0.22)
        : data.surface;
    final countFg = selected ? selectedFg : data.accent;

    return Semantics(
      button: true,
      selected: selected,
      label: '${data.label} filter, ${data.count} records',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(99),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? data.accent : theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: selected
                    ? data.accent
                    : theme.colorScheme.outlineVariant.withValues(alpha: 0.85),
                width: selected ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  Icon(Icons.check_rounded, size: 15, color: iconColor),
                  const SizedBox(width: 4),
                ] else ...[
                  Icon(data.icon, size: 15, color: iconColor),
                  const SizedBox(width: 6),
                ],
                Text(
                  data.label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: fgColor,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 7),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(
                    color: countBg,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${data.count}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: countFg,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
