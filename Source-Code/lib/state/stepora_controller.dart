import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../services/stepora_storage.dart';

/// Holds Stepora's application records, dashboard filter state, and theme mode.
class SteporaController extends ChangeNotifier {
  SteporaController({SteporaStorage? storage})
      : _storage = storage ?? SteporaStorage();

  final SteporaStorage _storage;

  List<ApplicationRecord> _records = [];
  ThemeMode _themeMode = ThemeMode.system;
  ApplicationStatus? _selectedFilter;
  String _searchQuery = '';
  int _selectedTabIndex = 0;
  bool _isLoaded = false;

  List<ApplicationRecord> get records => List.unmodifiable(_records);
  ThemeMode get themeMode => _themeMode;
  ApplicationStatus? get selectedFilter => _selectedFilter;
  String get searchQuery => _searchQuery;
  int get selectedTabIndex => _selectedTabIndex;
  bool get isLoaded => _isLoaded;

  int get totalCount => _records.length;

  int countForStatus(ApplicationStatus status) {
    return _records.where((record) => record.status == status).length;
  }

  int get inProgressCount => countForStatus(ApplicationStatus.inProgress);
  int get completedCount => countForStatus(ApplicationStatus.completed);
  int get needsAttentionCount => countForStatus(ApplicationStatus.needsAttention);

  List<ApplicationRecord> recordsForStatus(ApplicationStatus status) {
    final list = _records.where((record) => record.status == status).toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  List<ApplicationRecord> get recentRecords {
    final list = List<ApplicationRecord>.from(_records);
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list.take(4).toList();
  }

  List<ApplicationRecord> get filteredRecords {
    final query = _searchQuery.trim().toLowerCase();
    final list = _records.where((record) {
      if (_selectedFilter != null && record.status != _selectedFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return record.title.toLowerCase().contains(query) ||
          record.organization.toLowerCase().contains(query) ||
          record.category.toLowerCase().contains(query) ||
          record.nextStep.toLowerCase().contains(query) ||
          record.eligibility.toLowerCase().contains(query) ||
          record.notes.toLowerCase().contains(query) ||
          record.documents.any((d) => d.toLowerCase().contains(query)) ||
          record.steps.any((s) => s.toLowerCase().contains(query)) ||
          record.comments.any((c) => c.text.toLowerCase().contains(query));
    }).toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  void clearFilters() {
    _selectedFilter = null;
    _searchQuery = '';
    notifyListeners();
  }

  Future<void> initialize() async {
    _records = await _storage.loadRecords();
    _themeMode = await _storage.loadThemeMode();
    _isLoaded = true;
    notifyListeners();
  }

  void setTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void openApplicationsWithFilter(ApplicationStatus? status) {
    _selectedFilter = status;
    _selectedTabIndex = 1;
    notifyListeners();
  }

  void setFilter(ApplicationStatus? status) {
    _selectedFilter = status;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage.saveThemeMode(mode);
  }

  Future<void> addRecord({
    required String title,
    required String organization,
    required String category,
    required ApplicationStatus status,
    required String nextStep,
    DateTime? dueDate,
    String eligibility = '',
    List<String> documents = const [],
    List<String> steps = const [],
    String notes = '',
  }) async {
    final now = DateTime.now();
    final record = ApplicationRecord(
      id: 'app-${now.microsecondsSinceEpoch}',
      title: title.trim(),
      organization: organization.trim().isEmpty ? 'General' : organization.trim(),
      category: category.trim().isEmpty ? 'Application' : category.trim(),
      status: status,
      nextStep: nextStep.trim().isEmpty ? 'Review next step' : nextStep.trim(),
      dueDate: dueDate,
      submittedAt: now,
      eligibility: eligibility.trim(),
      documents: documents,
      steps: steps,
      notes: notes.trim(),
      updatedAt: now,
    );
    _records = [record, ..._records];
    notifyListeners();
    await _storage.saveRecords(_records);
  }

  Future<void> updateRecord(ApplicationRecord updated) async {
    final validReadyDocs = updated.readyDocuments
        .where((doc) => updated.documents.contains(doc))
        .toList();
    final maxStep = updated.steps.length;
    final clampedStep = updated.currentStepIndex.clamp(0, maxStep);
    _records = _records.map((record) {
      if (record.id != updated.id) return record;
      return updated.copyWith(
        readyDocuments: validReadyDocs,
        currentStepIndex: clampedStep,
        updatedAt: DateTime.now(),
      );
    }).toList();
    notifyListeners();
    await _storage.saveRecords(_records);
  }

  Future<void> setCurrentStep(String id, int stepIndex) async {
    _records = _records.map((record) {
      if (record.id != id) return record;
      final clamped = stepIndex.clamp(0, record.steps.length);
      return record.copyWith(
        currentStepIndex: clamped,
        updatedAt: DateTime.now(),
      );
    }).toList();
    notifyListeners();
    await _storage.saveRecords(_records);
  }

  Future<void> toggleDocumentReady(String id, String document) async {
    _records = _records.map((record) {
      if (record.id != id) return record;
      final nextReady = List<String>.from(record.readyDocuments);
      if (nextReady.contains(document)) {
        nextReady.remove(document);
      } else {
        nextReady.add(document);
      }
      return record.copyWith(
        readyDocuments: nextReady,
        updatedAt: DateTime.now(),
      );
    }).toList();
    notifyListeners();
    await _storage.saveRecords(_records);
  }

  Future<void> updateStatus(String id, ApplicationStatus status) async {
    _records = _records.map((record) {
      if (record.id != id) return record;
      return record.copyWith(status: status, updatedAt: DateTime.now());
    }).toList();
    notifyListeners();
    await _storage.saveRecords(_records);
  }

  Future<void> addComment(String recordId, String text) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;

    final comment = ApplicationComment(
      id: 'c-${DateTime.now().microsecondsSinceEpoch}',
      text: cleaned,
      createdAt: DateTime.now(),
    );

    _records = _records.map((record) {
      if (record.id != recordId) return record;
      return record.copyWith(
        comments: [comment, ...record.comments],
        updatedAt: DateTime.now(),
      );
    }).toList();
    notifyListeners();
    await _storage.saveRecords(_records);
  }

  Future<void> deleteRecord(String id) async {
    _records = _records.where((record) => record.id != id).toList();
    notifyListeners();
    await _storage.saveRecords(_records);
  }

  Future<void> resetSampleData() async {
    _records = SteporaStorage.seedRecords();
    _selectedFilter = null;
    _searchQuery = '';
    notifyListeners();
    await _storage.saveRecords(_records);
  }

  ApplicationRecord? findById(String id) {
    for (final record in _records) {
      if (record.id == id) return record;
    }
    return null;
  }
}
