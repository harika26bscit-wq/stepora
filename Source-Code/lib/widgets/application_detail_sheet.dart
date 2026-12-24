import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../state/stepora_controller.dart';
import '../theme/stepora_theme.dart';
import '../utils/date_formatters.dart';
import 'application_form_dialog.dart';
import 'application_list_card.dart';
import 'next_action_callout.dart';

Future<bool> confirmDeleteApplication({
  required BuildContext context,
  required SteporaController controller,
  required ApplicationRecord record,
}) async {
  final shouldDelete = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete application?'),
      content: Text('Remove "${record.title}" and its saved comments?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(dialogContext).colorScheme.error,
            foregroundColor: Theme.of(dialogContext).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (shouldDelete == true) {
    await controller.deleteRecord(record.id);
    return true;
  }
  return false;
}

Future<void> showApplicationDetailSheet({
  required BuildContext context,
  required SteporaController controller,
  required String recordId,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => _ApplicationDetailsScreen(
        controller: controller,
        recordId: recordId,
      ),
    ),
  );
}

class _ApplicationDetailsScreen extends StatefulWidget {
  const _ApplicationDetailsScreen({
    required this.controller,
    required this.recordId,
  });

  final SteporaController controller;
  final String recordId;

  @override
  State<_ApplicationDetailsScreen> createState() =>
      _ApplicationDetailsScreenState();
}

class _ApplicationDetailsScreenState extends State<_ApplicationDetailsScreen> {
  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    _commentController.clear();
    await widget.controller.addComment(widget.recordId, text);
    if (mounted) {
      _commentFocusNode.requestFocus();
    }
  }

  Future<void> _confirmDelete(ApplicationRecord record) async {
    final deleted = await confirmDeleteApplication(
      context: context,
      controller: widget.controller,
      record: record,
    );
    if (deleted && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final record = widget.controller.findById(widget.recordId);
        if (record == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Application Details')),
            body: const Center(child: Text('This record is no longer available.')),
          );
        }

        final urgency = deadlineUrgencyFor(record);
        final highlightDeadline = urgency == DeadlineUrgency.overdue ||
            urgency == DeadlineUrgency.today;
        final soonDeadline = urgency == DeadlineUrgency.soon;
        final deadlineColor = highlightDeadline
            ? palette.needsAttentionAccent
            : (soonDeadline
                ? palette.inProgressAccent
                : theme.colorScheme.onSurface);
        final deadlineSurface = highlightDeadline
            ? palette.needsAttentionSurface
            : (soonDeadline
                ? palette.inProgressSurface
                : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5));

        return Scaffold(
          appBar: AppBar(
            title: const Text('Record Details'),
            actions: [
              TextButton.icon(
                onPressed: () => showApplicationFormDialog(
                  context: context,
                  controller: widget.controller,
                  existing: record,
                ),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit'),
              ),
              TextButton.icon(
                onPressed: () => _confirmDelete(record),
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: const Text('Delete'),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header title + status badge.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  record.title,
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${record.organization} • ${record.category}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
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
                      const SizedBox(height: 18),

                      // Highlighted Next Action spotlight derived from saved process data.
                      NextActionCallout(record: record, compact: false),
                      const SizedBox(height: 18),

                      // 1. Application Details section.
                      _DetailSectionCard(
                        icon: Icons.description_outlined,
                        title: 'Application Details',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _InfoRow(label: 'Organization', value: record.organization),
                            const SizedBox(height: 10),
                            _InfoRow(label: 'Category', value: record.category),
                            const SizedBox(height: 14),
                            Text(
                              'Update Status',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: ApplicationStatus.values.map((status) {
                                final isSelected = record.status == status;
                                final accent = palette.accentFor(status);
                                final surface = palette.surfaceFor(status);

                                return ChoiceChip(
                                  showCheckmark: false,
                                  avatar: Icon(
                                    status.icon,
                                    size: 16,
                                    color: isSelected
                                        ? accent
                                        : theme.colorScheme.onSurfaceVariant,
                                  ),
                                  label: Text(
                                    status.label,
                                    style: TextStyle(
                                      color: isSelected
                                          ? accent
                                          : theme.colorScheme.onSurface,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                  selected: isSelected,
                                  selectedColor: surface,
                                  side: BorderSide(
                                    color: isSelected
                                        ? accent
                                        : theme.colorScheme.outlineVariant,
                                    width: isSelected ? 1.4 : 1.0,
                                  ),
                                  onSelected: (_) {
                                    widget.controller.updateStatus(record.id, status);
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 2. Eligibility section.
                      _DetailSectionCard(
                        icon: Icons.verified_user_outlined,
                        title: 'Eligibility',
                        child: Text(
                          record.eligibility.trim().isEmpty
                              ? 'No eligibility criteria added yet. Tap Edit to include requirements.'
                              : record.eligibility,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: record.eligibility.trim().isEmpty
                                ? theme.colorScheme.onSurfaceVariant
                                : theme.colorScheme.onSurface,
                            height: 1.45,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 3. Required Documents interactive checklist section.
                      _DetailSectionCard(
                        icon: Icons.folder_copy_outlined,
                        title: 'Required Documents',
                        trailing: record.documents.isEmpty
                            ? null
                            : Text(
                                '${record.readyDocumentsCount} of ${record.documents.length} ready',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: record.readyDocumentsCount ==
                                          record.documents.length
                                      ? palette.completedAccent
                                      : palette.inProgressAccent,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                        child: record.documents.isEmpty
                            ? Text(
                                'No required documents listed yet. Tap Edit to add a checklist.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              )
                            : _DocumentsChecklist(
                                record: record,
                                onToggle: (doc) => widget.controller
                                    .toggleDocumentReady(record.id, doc),
                              ),
                      ),
                      const SizedBox(height: 16),

                      // 4. Numbered Process Steps timeline section.
                      _DetailSectionCard(
                        icon: Icons.timeline_rounded,
                        title: 'Process Steps',
                        trailing: record.steps.isEmpty
                            ? null
                            : Text(
                                record.completedStepsCount == record.steps.length
                                    ? 'All steps completed'
                                    : '${record.completedStepsCount} of ${record.steps.length} completed',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: record.completedStepsCount ==
                                          record.steps.length
                                      ? palette.completedAccent
                                      : palette.inProgressAccent,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                        child: record.steps.isEmpty
                            ? Text(
                                'No process steps listed yet. Tap Edit to add timeline steps.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              )
                            : _ProcessStepsTimeline(
                                record: record,
                                onSelectStep: (index) => widget.controller
                                    .setCurrentStep(record.id, index),
                              ),
                      ),
                      const SizedBox(height: 16),

                      // 5. Dates & Deadlines section with clear meaning for each date.
                      _DetailSectionCard(
                        icon: Icons.event_outlined,
                        title: 'Dates & Deadlines',
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: deadlineSurface,
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: (highlightDeadline || soonDeadline
                                      ? deadlineColor
                                      : theme.colorScheme.outlineVariant)
                                  .withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                urgency.icon,
                                size: 12,
                                color: highlightDeadline || soonDeadline
                                    ? deadlineColor
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                urgency.badgeLabel,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: highlightDeadline || soonDeadline
                                      ? deadlineColor
                                      : theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        child: Column(
                          children: [
                            _LabeledDateRow(
                              icon: urgency.icon,
                              label: 'Application Deadline',
                              description: 'Target date to finish the next action',
                              value: formatDueSummary(
                                record.dueDate,
                                isCompleted: record.status ==
                                    ApplicationStatus.completed,
                              ),
                              accent: highlightDeadline || soonDeadline
                                  ? deadlineColor
                                  : theme.colorScheme.onSurfaceVariant,
                              emphasize: highlightDeadline || soonDeadline,
                            ),
                            const Divider(height: 22),
                            _LabeledDateRow(
                              icon: Icons.flag_outlined,
                              label: 'Submitted / Started',
                              description: 'When this application was started',
                              value: record.submittedAt == null
                                  ? 'Not recorded'
                                  : formatStandardDate(record.submittedAt!),
                              accent: palette.totalAccent,
                            ),
                            const Divider(height: 22),
                            _LabeledDateRow(
                              icon: Icons.history_rounded,
                              label: 'Last Updated',
                              description: 'Most recent status, doc, or note edit',
                              value:
                                  '${formatStandardDate(record.updatedAt)} (${formatRelativeTime(record.updatedAt)})',
                              accent: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 6. Notes & Comments section.
                      _DetailSectionCard(
                        icon: Icons.sticky_note_2_outlined,
                        title: 'Notes',
                        trailing: Text(
                          '${record.comments.length} comment${record.comments.length == 1 ? '' : 's'}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (record.notes.trim().isNotEmpty) ...[
                              Text(
                                record.notes,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 16),
                              const Divider(height: 1),
                              const SizedBox(height: 16),
                            ],
                            Text(
                              'Comments',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Press Enter to post a comment.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _commentController,
                                    focusNode: _commentFocusNode,
                                    textInputAction: TextInputAction.send,
                                    onSubmitted: (_) => _submitComment(),
                                    decoration: const InputDecoration(
                                      hintText: 'Add a note or comment...',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton.filled(
                                  tooltip: 'Post comment',
                                  onPressed: _submitComment,
                                  icon: const Icon(Icons.send_rounded, size: 18),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            if (record.comments.isEmpty)
                              Text(
                                'No comments yet.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              )
                            else
                              for (final comment in record.comments)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: theme
                                          .colorScheme.surfaceContainerHighest
                                          .withValues(alpha: 0.45),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          comment.text,
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Posted: ${formatStandardDate(comment.createdAt)} · ${formatRelativeTime(comment.createdAt)}',
                                          style:
                                              theme.textTheme.labelSmall?.copyWith(
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ProcessStepsTimeline extends StatelessWidget {
  const _ProcessStepsTimeline({
    required this.record,
    required this.onSelectStep,
  });

  final ApplicationRecord record;
  final ValueChanged<int> onSelectStep;

  Color _accentFor(
    BuildContext context,
    StepTimelineState state,
  ) {
    final palette = context.statusPalette;
    switch (state) {
      case StepTimelineState.completed:
        return palette.completedAccent;
      case StepTimelineState.current:
        return record.status == ApplicationStatus.needsAttention
            ? palette.needsAttentionAccent
            : palette.inProgressAccent;
      case StepTimelineState.upcoming:
        return Theme.of(context).colorScheme.onSurfaceVariant;
    }
  }

  Color _surfaceFor(
    BuildContext context,
    StepTimelineState state,
  ) {
    final palette = context.statusPalette;
    switch (state) {
      case StepTimelineState.completed:
        return palette.completedSurface;
      case StepTimelineState.current:
        return record.status == ApplicationStatus.needsAttention
            ? palette.needsAttentionSurface
            : palette.inProgressSurface;
      case StepTimelineState.upcoming:
        return Theme.of(context).colorScheme.surfaceContainerHighest;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;
    final currentAccent = _accentFor(context, StepTimelineState.current);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Calm accessible legend (icon + text, never color alone).
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            _TimelineLegendItem(
              icon: StepTimelineState.completed.icon,
              label: 'Completed',
              color: palette.completedAccent,
            ),
            _TimelineLegendItem(
              icon: StepTimelineState.current.icon,
              label: 'Current',
              color: currentAccent,
            ),
            _TimelineLegendItem(
              icon: StepTimelineState.upcoming.icon,
              label: 'Upcoming',
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Tap any step to mark it as your current stage.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),

        // Vertical numbered timeline rows.
        for (int i = 0; i < record.steps.length; i++) ...[
          Builder(
            builder: (context) {
              final state = record.stepStateAt(i);
              final isLast = i == record.steps.length - 1;
              final accent = _accentFor(context, state);
              final surface = _surfaceFor(context, state);
              final isCompleted = state == StepTimelineState.completed;
              final isCurrent = state == StepTimelineState.current;
              final nextLineColor = isCompleted
                  ? palette.completedAccent.withValues(alpha: 0.55)
                  : theme.colorScheme.outlineVariant;

              return Semantics(
                button: true,
                label: 'Step ${i + 1}: ${record.steps[i]}, ${state.label}',
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Left timeline node + vertical connector line.
                      SizedBox(
                        width: 34,
                        child: Column(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? palette.completedAccent
                                    : (isCurrent ? surface : theme.colorScheme.surface),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isCompleted
                                      ? palette.completedAccent
                                      : (isCurrent
                                          ? accent
                                          : theme.colorScheme.outlineVariant),
                                  width: isCurrent ? 2.2 : 1.4,
                                ),
                              ),
                              child: isCompleted
                                  ? Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: theme.colorScheme.onPrimary,
                                    )
                                  : Text(
                                      '${i + 1}',
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        color: accent,
                                        fontWeight: isCurrent
                                            ? FontWeight.w800
                                            : FontWeight.w600,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                            ),
                            if (!isLast)
                              Expanded(
                                child: Container(
                                  width: 2,
                                  margin: const EdgeInsets.symmetric(vertical: 4),
                                  color: nextLineColor,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Right step content card/tile.
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
                          child: Material(
                            color: isCurrent
                                ? surface.withValues(alpha: 0.72)
                                : (isCompleted
                                    ? palette.completedSurface.withValues(alpha: 0.28)
                                    : Colors.transparent),
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              onTap: () => onSelectStep(i),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isCurrent
                                        ? accent.withValues(alpha: 0.45)
                                        : (isCompleted
                                            ? palette.completedAccent
                                                .withValues(alpha: 0.2)
                                            : theme.colorScheme.outlineVariant
                                                .withValues(alpha: 0.55)),
                                    width: isCurrent ? 1.3 : 1.0,
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Step ${i + 1}',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: accent,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            record.steps[i],
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                              fontWeight: isCurrent
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              color: state ==
                                                      StepTimelineState.upcoming
                                                  ? theme.colorScheme
                                                      .onSurfaceVariant
                                                  : theme.colorScheme.onSurface,
                                              height: 1.35,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isCurrent || isCompleted
                                            ? surface
                                            : theme.colorScheme
                                                .surfaceContainerHighest
                                                .withValues(alpha: 0.65),
                                        borderRadius: BorderRadius.circular(99),
                                        border: Border.all(
                                          color: accent.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            state.icon,
                                            size: 12,
                                            color: accent,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            state.label,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: accent,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}

class _TimelineLegendItem extends StatelessWidget {
  const _TimelineLegendItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}

class _DocumentsChecklist extends StatelessWidget {
  const _DocumentsChecklist({
    required this.record,
    required this.onToggle,
  });

  final ApplicationRecord record;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;
    final total = record.documents.length;
    final ready = record.readyDocumentsCount;
    final progress = record.documentsProgress;
    final allReady = ready == total && total > 0;
    final pct = (progress * 100).round();
    final progressColor = allReady
        ? palette.completedAccent
        : (ready == 0 ? palette.needsAttentionAccent : palette.inProgressAccent);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress bar and summary row.
        Row(
          children: [
            Icon(
              allReady
                  ? Icons.check_circle_outline_rounded
                  : Icons.timelapse_rounded,
              size: 16,
              color: progressColor,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                allReady
                    ? 'All required documents are ready.'
                    : '${total - ready} still needed — tap a document to update.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$pct%',
              style: theme.textTheme.labelMedium?.copyWith(
                color: progressColor,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            color: progressColor,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
          ),
        ),
        const SizedBox(height: 16),

        // Interactive checklist items.
        for (int i = 0; i < record.documents.length; i++) ...[
          _DocumentChecklistTile(
            name: record.documents[i],
            isReady: record.isDocumentReady(record.documents[i]),
            onTap: () => onToggle(record.documents[i]),
          ),
          if (i < record.documents.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }
}

class _DocumentChecklistTile extends StatelessWidget {
  const _DocumentChecklistTile({
    required this.name,
    required this.isReady,
    required this.onTap,
  });

  final String name;
  final bool isReady;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;
    final accent =
        isReady ? palette.completedAccent : palette.needsAttentionAccent;
    final surface =
        isReady ? palette.completedSurface : palette.needsAttentionSurface;
    final statusLabel = isReady ? 'Ready' : 'Still needed';
    final statusIcon =
        isReady ? Icons.check_circle_outline_rounded : Icons.schedule_rounded;

    return Semantics(
      button: true,
      checked: isReady,
      label: '$name, $statusLabel. Tap to toggle.',
      child: Material(
        color: isReady
            ? palette.completedSurface.withValues(alpha: 0.45)
            : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isReady
                    ? palette.completedAccent.withValues(alpha: 0.35)
                    : theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
            child: Row(
              children: [
                Checkbox(
                  value: isReady,
                  onChanged: (_) => onTap(),
                  activeColor: palette.completedAccent,
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    name,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: accent.withValues(alpha: 0.32)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 13, color: accent),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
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

class _DetailSectionCard extends StatelessWidget {
  const _DetailSectionCard({
    required this.icon,
    required this.title,
    required this.child,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: context.statusPalette.totalAccent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _LabeledDateRow extends StatelessWidget {
  const _LabeledDateRow({
    required this.icon,
    required this.label,
    required this.description,
    required this.value,
    required this.accent,
    this.emphasize = false,
  });

  final IconData icon;
  final String label;
  final String description;
  final String value;
  final Color accent;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: emphasize ? 0.14 : 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                description,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
                  color: emphasize ? accent : theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 148,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
