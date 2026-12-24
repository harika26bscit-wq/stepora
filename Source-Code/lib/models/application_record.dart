import 'package:flutter/material.dart';

/// Tracks the lifecycle status of a Stepora application record.
enum ApplicationStatus {
  inProgress('in_progress', 'In Progress', 'Active', 'Currently active'),
  completed('completed', 'Completed', 'Completed', 'Finished'),
  needsAttention(
    'needs_attention',
    'Needs Attention',
    'Needs Attention',
    'Action required',
  );

  const ApplicationStatus(
    this.storageKey,
    this.label,
    this.overviewLabel,
    this.shortDescription,
  );

  final String storageKey;
  final String label;
  final String overviewLabel;
  final String shortDescription;

  IconData get icon {
    switch (this) {
      case ApplicationStatus.inProgress:
        return Icons.timelapse_rounded;
      case ApplicationStatus.completed:
        return Icons.check_circle_outline_rounded;
      case ApplicationStatus.needsAttention:
        return Icons.warning_amber_rounded;
    }
  }

  static ApplicationStatus fromStorageKey(String? raw) {
    for (final status in ApplicationStatus.values) {
      if (status.storageKey == raw) return status;
    }
    return ApplicationStatus.inProgress;
  }
}

/// A timestamped note/comment attached to an application record.
class ApplicationComment {
  const ApplicationComment({
    required this.id,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String text;
  final DateTime createdAt;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ApplicationComment.fromJson(Map<String, dynamic> json) {
    return ApplicationComment(
      id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
      text: json['text'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

/// Visual state of a step inside the numbered process timeline.
enum StepTimelineState {
  completed('Completed', Icons.check_circle_outline_rounded),
  current('Current', Icons.timelapse_rounded),
  upcoming('Upcoming', Icons.radio_button_unchecked_rounded);

  const StepTimelineState(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Core saved record displayed across Stepora dashboard and application views.
class ApplicationRecord {
  const ApplicationRecord({
    required this.id,
    required this.title,
    required this.organization,
    required this.category,
    required this.status,
    required this.nextStep,
    required this.updatedAt,
    this.dueDate,
    this.submittedAt,
    this.eligibility = '',
    this.documents = const [],
    this.readyDocuments = const [],
    this.steps = const [],
    this.currentStepIndex = 0,
    this.notes = '',
    this.comments = const [],
  });

  final String id;
  final String title;
  final String organization;
  final String category;
  final ApplicationStatus status;
  final String nextStep;
  final DateTime updatedAt;
  final DateTime? dueDate;
  final DateTime? submittedAt;
  final String eligibility;
  final List<String> documents;
  final List<String> readyDocuments;
  final List<String> steps;
  final int currentStepIndex;
  final String notes;
  final List<ApplicationComment> comments;

  int get effectiveCurrentStepIndex {
    if (steps.isEmpty) return 0;
    if (status == ApplicationStatus.completed) return steps.length;
    if (currentStepIndex < 0) return 0;
    if (currentStepIndex > steps.length) return steps.length;
    return currentStepIndex;
  }

  int get completedStepsCount => effectiveCurrentStepIndex;

  StepTimelineState stepStateAt(int index) {
    final active = effectiveCurrentStepIndex;
    if (index < active) return StepTimelineState.completed;
    if (index == active) return StepTimelineState.current;
    return StepTimelineState.upcoming;
  }

  bool isDocumentReady(String document) => readyDocuments.contains(document);

  int get readyDocumentsCount {
    return documents.where((doc) => readyDocuments.contains(doc)).length;
  }

  double get documentsProgress {
    if (documents.isEmpty) return 0;
    return readyDocumentsCount / documents.length;
  }

  List<String> get missingDocuments {
    return documents.where((doc) => !readyDocuments.contains(doc)).toList();
  }

  String? get currentTimelineStep {
    final active = effectiveCurrentStepIndex;
    if (steps.isEmpty || active >= steps.length) return null;
    return steps[active];
  }

  /// Clear next action derived directly from saved process information.
  String get recommendedNextAction {
    final savedNext = nextStep.trim();
    if (status == ApplicationStatus.completed) {
      return savedNext.isNotEmpty
          ? savedNext
          : 'Application completed — no further action needed.';
    }
    if (savedNext.isNotEmpty) return savedNext;
    if (missingDocuments.isNotEmpty) {
      return 'Prepare document: ${missingDocuments.first}';
    }
    final activeStep = currentTimelineStep;
    if (activeStep != null) {
      return 'Continue Step ${effectiveCurrentStepIndex + 1}: $activeStep';
    }
    return 'Review application status';
  }

  /// Concise supporting context pulled strictly from saved documents, steps, or deadline.
  String get nextActionContext {
    if (status == ApplicationStatus.completed) {
      return 'All required actions finished';
    }
    final missing = missingDocuments;
    if (missing.isNotEmpty) {
      final countLabel = missing.length == 1
          ? '1 doc still needed'
          : '${missing.length} docs still needed';
      return '$countLabel (${missing.first})';
    }
    final activeStep = currentTimelineStep;
    if (activeStep != null) {
      return 'Step ${effectiveCurrentStepIndex + 1} of ${steps.length}: $activeStep';
    }
    return 'From your saved process record';
  }

  ApplicationRecord copyWith({
    String? id,
    String? title,
    String? organization,
    String? category,
    ApplicationStatus? status,
    String? nextStep,
    DateTime? updatedAt,
    DateTime? dueDate,
    bool clearDueDate = false,
    DateTime? submittedAt,
    String? eligibility,
    List<String>? documents,
    List<String>? readyDocuments,
    List<String>? steps,
    int? currentStepIndex,
    String? notes,
    List<ApplicationComment>? comments,
  }) {
    return ApplicationRecord(
      id: id ?? this.id,
      title: title ?? this.title,
      organization: organization ?? this.organization,
      category: category ?? this.category,
      status: status ?? this.status,
      nextStep: nextStep ?? this.nextStep,
      updatedAt: updatedAt ?? this.updatedAt,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      submittedAt: submittedAt ?? this.submittedAt,
      eligibility: eligibility ?? this.eligibility,
      documents: documents ?? this.documents,
      readyDocuments: readyDocuments ?? this.readyDocuments,
      steps: steps ?? this.steps,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      notes: notes ?? this.notes,
      comments: comments ?? this.comments,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'organization': organization,
      'category': category,
      'status': status.storageKey,
      'nextStep': nextStep,
      'updatedAt': updatedAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'submittedAt': submittedAt?.toIso8601String(),
      'eligibility': eligibility,
      'documents': documents,
      'readyDocuments': readyDocuments,
      'steps': steps,
      'currentStepIndex': currentStepIndex,
      'notes': notes,
      'comments': comments.map((c) => c.toJson()).toList(),
    };
  }

  factory ApplicationRecord.fromJson(Map<String, dynamic> json) {
    final rawComments = json['comments'];
    final parsedComments = rawComments is List
        ? rawComments
            .whereType<Map<String, dynamic>>()
            .map(ApplicationComment.fromJson)
            .where((c) => c.text.trim().isNotEmpty)
            .toList()
        : <ApplicationComment>[];

    final rawDocs = json['documents'];
    final parsedDocs = rawDocs is List
        ? rawDocs.whereType<String>().map((d) => d.trim()).where((d) => d.isNotEmpty).toList()
        : <String>[];

    final rawReadyDocs = json['readyDocuments'];
    final parsedReadyDocs = rawReadyDocs is List
        ? rawReadyDocs
            .whereType<String>()
            .map((d) => d.trim())
            .where((d) => d.isNotEmpty && parsedDocs.contains(d))
            .toList()
        : <String>[];

    final rawSteps = json['steps'];
    final parsedSteps = rawSteps is List
        ? rawSteps.whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
        : <String>[];

    return ApplicationRecord(
      id: json['id'] as String? ?? DateTime.now().microsecondsSinceEpoch.toString(),
      title: json['title'] as String? ?? 'Untitled Application',
      organization: json['organization'] as String? ?? 'General',
      category: json['category'] as String? ?? 'Application',
      status: ApplicationStatus.fromStorageKey(json['status'] as String?),
      nextStep: json['nextStep'] as String? ?? 'Review status',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      dueDate: DateTime.tryParse(json['dueDate'] as String? ?? ''),
      submittedAt: DateTime.tryParse(json['submittedAt'] as String? ?? ''),
      eligibility: json['eligibility'] as String? ?? '',
      documents: parsedDocs,
      readyDocuments: parsedReadyDocs,
      steps: parsedSteps,
      currentStepIndex: (json['currentStepIndex'] as num?)?.toInt() ?? 0,
      notes: json['notes'] as String? ?? '',
      comments: parsedComments,
    );
  }
}
