import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/application_record.dart';

/// Handles offline-first persistence for Stepora records and user preferences.
class SteporaStorage {
  static const String _recordsKey = 'stepora_applications_v1';
  static const String _themeModeKey = 'stepora_theme_mode_v1';

  Future<List<ApplicationRecord>> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_recordsKey);
    if (rawJson == null || rawJson.trim().isEmpty) {
      final seeded = seedRecords();
      await saveRecords(seeded);
      return seeded;
    }

    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) return seedRecords();
      return decoded
          .whereType<Map>()
          .map((item) => ApplicationRecord.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } catch (_) {
      return seedRecords();
    }
  }

  Future<void> saveRecords(List<ApplicationRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(records.map((r) => r.toJson()).toList());
    await prefs.setString(_recordsKey, encoded);
  }

  Future<ThemeMode> loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_themeModeKey);
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  /// Provides realistic initial application records on first launch only.
  static List<ApplicationRecord> seedRecords() {
    final now = DateTime.now();
    return [
      ApplicationRecord(
        id: 'app-1',
        title: 'Product Design Fellowship',
        organization: 'Northwind Labs',
        category: 'Fellowship',
        status: ApplicationStatus.inProgress,
        nextStep: 'Technical interview scheduled for Friday',
        dueDate: now.add(const Duration(days: 3)),
        submittedAt: now.subtract(const Duration(days: 7)),
        eligibility: 'Final-year students or recent graduates with 2+ portfolio case studies.',
        documents: ['Resume PDF', 'Portfolio deck', 'Cover note'],
        readyDocuments: ['Resume PDF', 'Portfolio deck'],
        steps: [
          'Submit application and portfolio link',
          'Complete initial screening call',
          'Technical design review interview',
          'Final decision & cohort onboarding',
        ],
        currentStepIndex: 2,
        notes: 'Portfolio deck and case study PDF submitted.',
        updatedAt: now.subtract(const Duration(hours: 3)),
        comments: [
          ApplicationComment(
            id: 'c-1',
            text: 'Sent updated case study link to recruiter.',
            createdAt: now.subtract(const Duration(hours: 4)),
          ),
        ],
      ),
      ApplicationRecord(
        id: 'app-2',
        title: 'Cloud Systems Internship',
        organization: 'Cedar Health',
        category: 'Internship',
        status: ApplicationStatus.needsAttention,
        nextStep: 'Upload signed transcript before deadline',
        dueDate: now.add(const Duration(days: 1)),
        submittedAt: now.subtract(const Duration(days: 5)),
        eligibility: 'Enrolled undergraduate in Computer Science, IT, or related field.',
        documents: ['Updated CV', 'Signed semester transcript', 'Government photo ID'],
        readyDocuments: ['Updated CV', 'Government photo ID'],
        steps: [
          'Create portal profile',
          'Upload required academic documents',
          'Complete online technical assessment',
        ],
        currentStepIndex: 1,
        notes: 'Portal flagged missing semester transcript.',
        updatedAt: now.subtract(const Duration(hours: 9)),
        comments: [
          ApplicationComment(
            id: 'c-2',
            text: 'Requested stamped PDF copy from registrar.',
            createdAt: now.subtract(const Duration(days: 1)),
          ),
        ],
      ),
      ApplicationRecord(
        id: 'app-3',
        title: 'Mobile Engineering Grant',
        organization: 'Civic Builders Fund',
        category: 'Grant',
        status: ApplicationStatus.completed,
        nextStep: 'Approval received — onboarding packet archived',
        dueDate: now.subtract(const Duration(days: 4)),
        submittedAt: now.subtract(const Duration(days: 22)),
        eligibility: 'Open-source contributors building mobile tools for public benefit.',
        documents: ['Project proposal', 'Budget breakdown', 'Repository link'],
        readyDocuments: ['Project proposal', 'Budget breakdown', 'Repository link'],
        steps: [
          'Proposal submission',
          'Committee review',
          'Grant approval & packet archive',
        ],
        currentStepIndex: 3,
        notes: 'All required documents verified and approved.',
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      ApplicationRecord(
        id: 'app-4',
        title: 'UX Research Assistantship',
        organization: 'State Design Studio',
        category: 'Research',
        status: ApplicationStatus.inProgress,
        nextStep: 'Prepare 10-minute walkthrough slides',
        dueDate: now.add(const Duration(days: 6)),
        submittedAt: now.subtract(const Duration(days: 9)),
        eligibility: 'Experience running usability interviews or qualitative research.',
        documents: ['Research summary', 'Sample interview script'],
        readyDocuments: ['Research summary'],
        steps: [
          'Initial screening call',
          'Prepare 10-minute walkthrough presentation',
          'Panel Q&A',
        ],
        currentStepIndex: 1,
        notes: 'Shortlisted after initial screening call.',
        updatedAt: now.subtract(const Duration(days: 1, hours: 5)),
      ),
      ApplicationRecord(
        id: 'app-5',
        title: 'Annual Scholarship Renewal',
        organization: 'Meridian Foundation',
        category: 'Scholarship',
        status: ApplicationStatus.needsAttention,
        nextStep: 'Confirm faculty reference email address',
        dueDate: now.subtract(const Duration(days: 1)),
        submittedAt: now.subtract(const Duration(days: 14)),
        eligibility: 'Existing recipients maintaining good academic standing.',
        documents: ['Renewal form', 'Faculty reference confirmation'],
        readyDocuments: ['Renewal form'],
        steps: [
          'Submit annual renewal form',
          'Collect faculty reference confirmation',
          'Financial aid office sign-off',
        ],
        currentStepIndex: 1,
        notes: 'One reference invitation bounced earlier this week.',
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
      ApplicationRecord(
        id: 'app-6',
        title: 'Open Source Mentorship',
        organization: 'Flutter Community Cohort',
        category: 'Program',
        status: ApplicationStatus.completed,
        nextStep: 'Completed final milestone review',
        dueDate: now.subtract(const Duration(days: 10)),
        submittedAt: now.subtract(const Duration(days: 40)),
        eligibility: 'Community contributors who completed at least two merged PRs.',
        documents: ['Final project summary', 'Mentor evaluation'],
        readyDocuments: ['Final project summary', 'Mentor evaluation'],
        steps: [
          'Onboarding & issue selection',
          'Mid-cohort checkpoint',
          'Final milestone review & certificate',
        ],
        currentStepIndex: 3,
        notes: 'Certificate and project summary stored offline.',
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
    ];
  }
}
