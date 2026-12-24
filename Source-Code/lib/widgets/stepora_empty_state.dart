import 'package:flutter/material.dart';

import '../theme/stepora_theme.dart';

/// Calm, consistent empty-state card explaining what happened and what the user can do next.
class SteporaEmptyState extends StatelessWidget {
  const SteporaEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.primaryActionLabel,
    this.primaryActionIcon,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.secondaryActionIcon,
    this.onSecondaryAction,
    this.accentColor,
    this.surfaceColor,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? primaryActionLabel;
  final IconData? primaryActionIcon;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionLabel;
  final IconData? secondaryActionIcon;
  final VoidCallback? onSecondaryAction;
  final Color? accentColor;
  final Color? surfaceColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;
    final accent = accentColor ?? palette.totalAccent;
    final surface = surfaceColor ?? palette.totalSurface;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: surface,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 32, color: accent),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                if ((primaryActionLabel != null && onPrimaryAction != null) ||
                    (secondaryActionLabel != null &&
                        onSecondaryAction != null)) ...[
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      if (primaryActionLabel != null && onPrimaryAction != null)
                        FilledButton.icon(
                          onPressed: onPrimaryAction,
                          icon: Icon(
                            primaryActionIcon ?? Icons.add_rounded,
                            size: 18,
                          ),
                          label: Text(primaryActionLabel!),
                        ),
                      if (secondaryActionLabel != null &&
                          onSecondaryAction != null)
                        OutlinedButton.icon(
                          onPressed: onSecondaryAction,
                          icon: Icon(
                            secondaryActionIcon ?? Icons.arrow_back_rounded,
                            size: 17,
                          ),
                          label: Text(secondaryActionLabel!),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
