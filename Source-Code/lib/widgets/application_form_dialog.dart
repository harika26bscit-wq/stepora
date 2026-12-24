import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../state/stepora_controller.dart';
import '../theme/stepora_theme.dart';
import 'application_list_card.dart';

/// Opens the phone-friendly, card-organized Add / Edit process form.
Future<void> showApplicationFormDialog({
  required BuildContext context,
  required SteporaController controller,
  ApplicationRecord? existing,
}) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _ApplicationFormScreen(
        controller: controller,
        existing: existing,
      ),
    ),
  );
}

class _ApplicationFormScreen extends StatefulWidget {
  const _ApplicationFormScreen({
    required this.controller,
    this.existing,
  });

  final SteporaController controller;
  final ApplicationRecord? existing;

  @override
  State<_ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<_ApplicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _organizationController;
  late final TextEditingController _categoryController;
  late final TextEditingController _nextStepController;
  late final TextEditingController _eligibilityController;
  late final TextEditingController _documentsController;
  late final TextEditingController _stepsController;
  late final TextEditingController _notesController;
  late ApplicationStatus _status;
  DateTime? _dueDate;
  bool _isSaving = false;
  bool _didAttemptSubmit = false;
  final _titleFieldKey = GlobalKey<FormFieldState<String>>();
  final _orgFieldKey = GlobalKey<FormFieldState<String>>();
  final _nextStepFieldKey = GlobalKey<FormFieldState<String>>();

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _organizationController = TextEditingController(text: existing?.organization ?? '');
    _categoryController = TextEditingController(text: existing?.category ?? 'Application');
    _nextStepController = TextEditingController(text: existing?.nextStep ?? '');
    _eligibilityController = TextEditingController(text: existing?.eligibility ?? '');
    _documentsController =
        TextEditingController(text: (existing?.documents ?? []).join('\n'));
    _stepsController = TextEditingController(text: (existing?.steps ?? []).join('\n'));
    _notesController = TextEditingController(text: existing?.notes ?? '');
    _status = existing?.status ?? ApplicationStatus.inProgress;
    _dueDate = existing?.dueDate;

    for (final c in _allControllers) {
      c.addListener(_onFieldChanged);
    }
  }

  List<TextEditingController> get _allControllers => [
        _titleController,
        _organizationController,
        _categoryController,
        _nextStepController,
        _eligibilityController,
        _documentsController,
        _stepsController,
        _notesController,
      ];

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  bool get _hasChanges {
    final existing = widget.existing;
    if (existing == null) {
      return _titleController.text.trim().isNotEmpty ||
          _organizationController.text.trim().isNotEmpty ||
          _nextStepController.text.trim().isNotEmpty ||
          _notesController.text.trim().isNotEmpty;
    }

    final originalDocs = existing.documents.join('\n').trim();
    final originalSteps = existing.steps.join('\n').trim();
    final sameDate = (_dueDate == null && existing.dueDate == null) ||
        (_dueDate != null &&
            existing.dueDate != null &&
            _dueDate!.year == existing.dueDate!.year &&
            _dueDate!.month == existing.dueDate!.month &&
            _dueDate!.day == existing.dueDate!.day);

    return _titleController.text.trim() != existing.title.trim() ||
        _organizationController.text.trim() != existing.organization.trim() ||
        _categoryController.text.trim() != existing.category.trim() ||
        _nextStepController.text.trim() != existing.nextStep.trim() ||
        _eligibilityController.text.trim() != existing.eligibility.trim() ||
        _documentsController.text.trim() != originalDocs ||
        _stepsController.text.trim() != originalSteps ||
        _notesController.text.trim() != existing.notes.trim() ||
        _status != existing.status ||
        !sameDate;
  }

  void _resetToOriginal() {
    final existing = widget.existing;
    if (existing == null) return;
    setState(() {
      _titleController.text = existing.title;
      _organizationController.text = existing.organization;
      _categoryController.text = existing.category;
      _nextStepController.text = existing.nextStep;
      _eligibilityController.text = existing.eligibility;
      _documentsController.text = existing.documents.join('\n');
      _stepsController.text = existing.steps.join('\n');
      _notesController.text = existing.notes;
      _status = existing.status;
      _dueDate = existing.dueDate;
    });
  }

  @override
  void dispose() {
    for (final c in _allControllers) {
      c.removeListener(_onFieldChanged);
      c.dispose();
    }
    super.dispose();
  }

  List<String> _parseLines(String raw) {
    return raw
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  String? _validateTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter a name for this process so you can find it on your dashboard.';
    }
    if (trimmed.length < 3) {
      return 'Make the process name at least 3 characters long.';
    }
    return null;
  }

  String? _validateOrganization(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isNotEmpty && trimmed.length < 2) {
      return 'Enter at least 2 characters for the organization, or leave it blank.';
    }
    return null;
  }

  String? _validateNextStep(String? value) {
    final trimmed = value?.trim() ?? '';
    if (_status == ApplicationStatus.needsAttention && trimmed.isEmpty) {
      return 'Because this status needs attention, add a short next step explaining what to do.';
    }
    return null;
  }

  int get _validationErrorCount {
    int count = 0;
    if (_validateTitle(_titleController.text) != null) count++;
    if (_validateOrganization(_organizationController.text) != null) count++;
    if (_validateNextStep(_nextStepController.text) != null) count++;
    return count;
  }

  Future<void> _scrollToFirstInvalidField() async {
    final keys = [_titleFieldKey, _orgFieldKey, _nextStepFieldKey];
    for (final key in keys) {
      final state = key.currentState;
      final ctx = key.currentContext;
      if (state != null && state.hasError && ctx != null) {
        await Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 260),
          alignment: 0.2,
          curve: Curves.easeOut,
        );
        return;
      }
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    final isValid = _formKey.currentState!.validate();
    if (!isValid) {
      setState(() => _didAttemptSubmit = true);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToFirstInvalidField();
      });
      return;
    }

    setState(() => _isSaving = true);
    try {
      if (_isEditing) {
        await widget.controller.updateRecord(
          widget.existing!.copyWith(
            title: _titleController.text.trim(),
            organization: _organizationController.text.trim().isEmpty
                ? 'General'
                : _organizationController.text.trim(),
            category: _categoryController.text.trim().isEmpty
                ? 'Application'
                : _categoryController.text.trim(),
            status: _status,
            nextStep: _nextStepController.text.trim().isEmpty
                ? 'Review next step'
                : _nextStepController.text.trim(),
            dueDate: _dueDate,
            clearDueDate: _dueDate == null,
            eligibility: _eligibilityController.text.trim(),
            documents: _parseLines(_documentsController.text),
            steps: _parseLines(_stepsController.text),
            notes: _notesController.text.trim(),
          ),
        );
      } else {
        await widget.controller.addRecord(
          title: _titleController.text.trim(),
          organization: _organizationController.text.trim(),
          category: _categoryController.text.trim(),
          status: _status,
          nextStep: _nextStepController.text.trim(),
          dueDate: _dueDate,
          eligibility: _eligibilityController.text.trim(),
          documents: _parseLines(_documentsController.text),
          steps: _parseLines(_stepsController.text),
          notes: _notesController.text.trim(),
        );
      }

      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now.add(const Duration(days: 3)),
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null && mounted) {
      setState(() => _dueDate = picked);
    }
  }

  String _formatDateField(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day (${formatShortDate(date)})';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;
    final existing = widget.existing;
    final hasChanges = _hasChanges;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Cancel',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        title: Text(_isEditing ? 'Edit Process' : 'Add Process'),
        actions: [
          if (_isEditing && hasChanges)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: palette.needsAttentionSurface,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: palette.needsAttentionAccent.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    'Unsaved changes',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: palette.needsAttentionAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          autovalidateMode: _didAttemptSubmit
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Clear current-values overview banner when editing.
                    if (_isEditing && existing != null)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: palette.surfaceFor(existing.status),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: palette
                                .accentFor(existing.status)
                                .withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'CURRENT RECORD',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: palette.accentFor(existing.status),
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ),
                                if (hasChanges)
                                  TextButton.icon(
                                    onPressed: _resetToOriginal,
                                    style: TextButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      minimumSize: Size.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      foregroundColor:
                                          palette.accentFor(existing.status),
                                    ),
                                    icon: const Icon(Icons.restore_rounded, size: 15),
                                    label: const Text('Reset'),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              existing.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 10,
                              runSpacing: 6,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                StatusBadge(status: existing.status),
                                Text(
                                  '${existing.organization} • ${existing.category}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  formatDueLabel(
                                    existing.dueDate,
                                    isCompleted: existing.status ==
                                        ApplicationStatus.completed,
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: Text(
                          'Enter the key details below to track your new application or process.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ),
                    const SizedBox(height: 18),

                    // Validation summary notice (preserves all entered data).
                    if (_didAttemptSubmit && _validationErrorCount > 0) ...[
                      Semantics(
                        liveRegion: true,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer
                                .withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: theme.colorScheme.error
                                  .withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                size: 19,
                                color: theme.colorScheme.error,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _validationErrorCount == 1
                                      ? 'Please fix 1 highlighted field below. Everything you entered has been kept.'
                                      : 'Please fix $_validationErrorCount highlighted fields below. Everything you entered has been kept.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Card 1: Basic Information.
                    _FormSectionCard(
                      icon: Icons.description_outlined,
                      title: 'Basic Information',
                      subtitle: 'Core details shown on cards and search results.',
                      child: Column(
                        children: [
                          TextFormField(
                            key: _titleFieldKey,
                            controller: _titleController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Application / process name *',
                              hintText: 'e.g. Product Design Fellowship',
                              helperText: 'Required field.',
                              errorMaxLines: 3,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                            validator: _validateTitle,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: _orgFieldKey,
                            controller: _organizationController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Organization',
                              hintText: 'e.g. Northwind Labs',
                              helperText: 'University, company, or program name.',
                              errorMaxLines: 3,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                            validator: _validateOrganization,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _categoryController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              hintText: 'e.g. Internship, Scholarship, Grant',
                              helperText: 'Helps group and filter similar records.',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Card 2: Status, Next Step & Due Date.
                    _FormSectionCard(
                      icon: Icons.flag_outlined,
                      title: 'Status & Next Step',
                      subtitle: 'Keep progress and upcoming deadlines clear.',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEditing && existing != null
                                ? 'Status (saved: ${existing.status.label})'
                                : 'Status',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: ApplicationStatus.values.map((status) {
                              final isSelected = _status == status;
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
                                  width: isSelected ? 1.5 : 1.0,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                onSelected: (_) {
                                  setState(() => _status = status);
                                  if (_didAttemptSubmit) {
                                    _nextStepFieldKey.currentState?.validate();
                                  }
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            key: _nextStepFieldKey,
                            controller: _nextStepController,
                            textInputAction: TextInputAction.next,
                            maxLines: 2,
                            minLines: 1,
                            decoration: InputDecoration(
                              labelText: _status == ApplicationStatus.needsAttention
                                  ? 'Next step *'
                                  : 'Next step',
                              hintText: 'e.g. Upload signed transcript before Friday',
                              helperText: _status == ApplicationStatus.needsAttention
                                  ? 'Required when status is Needs Attention.'
                                  : 'What should happen next for this record?',
                              errorMaxLines: 3,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                            validator: _validateNextStep,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _isEditing && existing != null
                                ? 'Due date (saved: ${formatDueLabel(existing.dueDate, isCompleted: existing.status == ApplicationStatus.completed)})'
                                : 'Due date (optional)',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: _pickDueDate,
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(50),
                                    alignment: Alignment.centerLeft,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  icon: const Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _dueDate == null
                                        ? 'Choose a due date'
                                        : 'Due: ${_formatDateField(_dueDate!)}',
                                  ),
                                ),
                              ),
                              if (_dueDate != null) ...[
                                const SizedBox(width: 8),
                                IconButton.outlined(
                                  tooltip: 'Clear due date',
                                  onPressed: () => setState(() => _dueDate = null),
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Card 3: Optional Details.
                    _FormSectionCard(
                      icon: Icons.subject_rounded,
                      title: 'Additional Details',
                      subtitle: 'Optional requirements, documents, steps, and notes.',
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _eligibilityController,
                            maxLines: 3,
                            minLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Eligibility',
                              hintText: 'Key requirements, GPA, year, or criteria...',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _documentsController,
                            maxLines: 3,
                            minLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Documents',
                              hintText: 'Resume PDF\nOfficial transcript',
                              helperText: 'Enter one document per line.',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _stepsController,
                            maxLines: 4,
                            minLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Steps',
                              hintText: 'Submit portal form\nComplete screening call',
                              helperText: 'Enter one process step per line.',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _notesController,
                            maxLines: 3,
                            minLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Notes',
                              hintText: 'Links, contacts, or reminders...',
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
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
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: _isEditing
                  ? Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _isSaving
                                ? null
                                : () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: FilledButton.icon(
                            onPressed: _isSaving ? null : _save,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(50),
                            ),
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: Text(_isSaving ? 'Saving...' : 'Save Changes'),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _isSaving ? null : _save,
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                            ),
                            icon: const Icon(Icons.check_rounded, size: 18),
                            label: Text(_isSaving ? 'Saving...' : 'Save Process'),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextButton(
                          onPressed: _isSaving
                              ? null
                              : () => Navigator.of(context).pop(),
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget child;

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
                Icon(icon, size: 19, color: context.statusPalette.totalAccent),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}
