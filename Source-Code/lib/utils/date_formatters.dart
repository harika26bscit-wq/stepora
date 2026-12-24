import 'package:flutter/material.dart';

import '../models/application_record.dart';

const List<String> _monthNames = [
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

/// Consistent, unambiguous date format used across Stepora (e.g., "25 Dec 2026").
String formatStandardDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = _monthNames[date.month - 1];
  return '$day $month ${date.year}';
}

/// Concise relative time (e.g., "Just now", "3h ago", "Yesterday").
String formatRelativeTime(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return formatStandardDate(dateTime);
}

/// Calendar days between today (local midnight) and [dueDate].
int? daysUntilDue(DateTime? dueDate) {
  if (dueDate == null) return null;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final target = DateTime(dueDate.year, dueDate.month, dueDate.day);
  return target.difference(today).inDays;
}

/// Urgency tier derived strictly from the saved deadline and completion status.
enum DeadlineUrgency {
  none('No deadline', Icons.event_busy_outlined),
  overdue('Overdue', Icons.warning_amber_rounded),
  today('Due today', Icons.priority_high_rounded),
  soon('Upcoming', Icons.schedule_rounded),
  scheduled('Scheduled', Icons.calendar_today_outlined),
  completed('Closed', Icons.event_available_outlined);

  const DeadlineUrgency(this.badgeLabel, this.icon);

  final String badgeLabel;
  final IconData icon;
}

DeadlineUrgency deadlineUrgencyFor(ApplicationRecord record) {
  if (record.dueDate == null) return DeadlineUrgency.none;
  if (record.status == ApplicationStatus.completed) {
    return DeadlineUrgency.completed;
  }
  final diff = daysUntilDue(record.dueDate)!;
  if (diff < 0) return DeadlineUrgency.overdue;
  if (diff == 0) return DeadlineUrgency.today;
  if (diff <= 3) return DeadlineUrgency.soon;
  return DeadlineUrgency.scheduled;
}

/// True when an active record's deadline is overdue, due today, or within 3 days.
bool isDeadlineHighlighted(ApplicationRecord record) {
  final tier = deadlineUrgencyFor(record);
  return tier == DeadlineUrgency.overdue ||
      tier == DeadlineUrgency.today ||
      tier == DeadlineUrgency.soon;
}

/// True when an active record is overdue or due within the next 7 days.
bool isDeadlineUpcomingSoon(ApplicationRecord record) {
  if (record.status == ApplicationStatus.completed || record.dueDate == null) {
    return false;
  }
  return daysUntilDue(record.dueDate)! <= 7;
}

/// Clear, consistently formatted deadline label with what it means (e.g., "Due tomorrow · 25 Dec 2026").
String formatDueSummary(DateTime? dueDate, {required bool isCompleted}) {
  if (dueDate == null) return 'Not set';
  final formatted = formatStandardDate(dueDate);
  if (isCompleted) return formatted;

  final diff = daysUntilDue(dueDate)!;
  if (diff < 0) {
    final daysAgo = -diff;
    return 'Overdue by ${daysAgo}d · $formatted';
  }
  if (diff == 0) return 'Due today · $formatted';
  if (diff == 1) return 'Due tomorrow · $formatted';
  if (diff <= 7) return 'Due in ${diff}d · $formatted';
  return formatted;
}

/// Compact labeled deadline text for cards and chips.
String formatDueBadgeText(DateTime? dueDate, {required bool isCompleted}) {
  if (dueDate == null) return 'Deadline: Not set';
  final formatted = formatStandardDate(dueDate);
  if (isCompleted) return 'Deadline: $formatted';

  final diff = daysUntilDue(dueDate)!;
  if (diff < 0) return 'Overdue · $formatted';
  if (diff == 0) return 'Due today · $formatted';
  if (diff == 1) return 'Due tomorrow · $formatted';
  if (diff <= 7) return 'In ${diff}d · $formatted';
  return 'Deadline: $formatted';
}
