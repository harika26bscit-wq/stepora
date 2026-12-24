import 'package:flutter/material.dart';

import '../models/application_record.dart';
import '../state/stepora_controller.dart';
import '../theme/stepora_theme.dart';
import '../widgets/application_detail_sheet.dart';
import '../widgets/application_form_dialog.dart';
import '../widgets/application_list_card.dart';

class ApplicationsScreen extends StatefulWidget {
  const ApplicationsScreen({
    super.key,
    required this.controller,
  });

  final SteporaController controller;

  @override
  State<ApplicationsScreen> createState() => _ApplicationsScreenState();
}

class _ApplicationsScreenState extends State<ApplicationsScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.controller.searchQuery);
  }

  @override
  void didUpdateWidget(covariant ApplicationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_searchController.text != widget.controller.searchQuery) {
      _searchController.text = widget.controller.searchQuery;
      _searchController.selection = TextSelection.collapsed(
        offset: _searchController.text.length,
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _searchController.clear();
    widget.controller.setSearchQuery('');
  }

  void _clearAllFilters() {
    _searchController.clear();
    widget.controller.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = context.statusPalette;
    final controller = widget.controller;
    final filtered = controller.filteredRecords;
    final selected = controller.selectedFilter;
    final trimmedQuery = controller.searchQuery.trim();
    final hasActiveSearch = trimmedQuery.isNotEmpty;
    final hasAnyFilter = hasActiveSearch || selected != null;

    if (_searchController.text != controller.searchQuery &&
        !FocusScope.of(context).hasPrimaryFocus) {
      _searchController.text = controller.searchQuery;
    }

    final resultSummary = hasActiveSearch
        ? '${filtered.length} ${filtered.length == 1 ? 'match' : 'matches'} for "$trimmedQuery"${selected != null ? ' in ${selected.label}' : ''}'
        : (selected != null
            ? 'Showing ${filtered.length} ${selected.label.toLowerCase()} ${filtered.length == 1 ? 'record' : 'records'}'
            : 'Showing all ${controller.totalCount} ${controller.totalCount == 1 ? 'record' : 'records'}');

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Records',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Search, filter, and manage every saved application in one place.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: () => showApplicationFormDialog(
                      context: context,
                      controller: controller,
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Prominent, easy-to-spot search bar card.
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(
                    color: hasActiveSearch
                        ? palette.totalAccent.withValues(alpha: 0.65)
                        : palette.totalAccent.withValues(alpha: 0.3),
                    width: hasActiveSearch ? 1.5 : 1.1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  child: TextField(
                    controller: _searchController,
                    onChanged: controller.setSearchQuery,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText:
                          'Search by application, organization, step, or document...',
                      hintStyle: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: palette.totalAccent,
                        size: 22,
                      ),
                      suffixIcon: hasActiveSearch
                          ? IconButton(
                              tooltip: 'Clear search',
                              onPressed: _clearSearch,
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Accessible status filter chips.
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    avatar: Icon(
                      Icons.layers_outlined,
                      size: 16,
                      color: palette.totalAccent,
                    ),
                    label: Text('Total (${controller.totalCount})'),
                    selected: selected == null,
                    selectedColor: palette.totalSurface,
                    onSelected: (_) => controller.setFilter(null),
                  ),
                  for (final status in ApplicationStatus.values)
                    FilterChip(
                      avatar: Icon(
                        status.icon,
                        size: 16,
                        color: palette.accentFor(status),
                      ),
                      label: Text(
                        '${status.label} (${controller.countForStatus(status)})',
                      ),
                      selected: selected == status,
                      selectedColor: palette.surfaceFor(status),
                      side: BorderSide(
                        color: selected == status
                            ? palette.accentFor(status)
                            : theme.colorScheme.outlineVariant,
                      ),
                      onSelected: (_) => controller.setFilter(status),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // Live results summary row.
              Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      resultSummary,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (hasAnyFilter)
                    TextButton.icon(
                      onPressed: _clearAllFilters,
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.filter_alt_off_outlined, size: 15),
                      label: const Text('Clear filters'),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // Records list or friendly no-matches state.
              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 34,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: palette.totalSurface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                hasActiveSearch
                                    ? Icons.search_off_rounded
                                    : Icons.inbox_outlined,
                                size: 32,
                                color: palette.totalAccent,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              hasActiveSearch
                                  ? 'No matching records found'
                                  : (selected != null
                                      ? 'No ${selected.label.toLowerCase()} records yet'
                                      : 'No records saved yet'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              hasActiveSearch
                                  ? 'We couldn\'t find anything matching "$trimmedQuery"${selected != null ? ' in ${selected.label}' : ''}. Try a different keyword, or clear your search to see all records.'
                                  : (selected != null
                                      ? 'There are no applications marked ${selected.label} right now.'
                                      : 'Tap "Add" above to create your first application record.'),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                                height: 1.4,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: [
                                if (hasActiveSearch)
                                  FilledButton.tonalIcon(
                                    onPressed: _clearSearch,
                                    icon: const Icon(Icons.close_rounded, size: 17),
                                    label: const Text('Clear search'),
                                  ),
                                if (selected != null)
                                  OutlinedButton(
                                    onPressed: () => controller.setFilter(null),
                                    child: const Text('Show all statuses'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    for (int i = 0; i < filtered.length; i++) ...[
                      ApplicationListCard(
                        record: filtered[i],
                        onTap: () => showApplicationDetailSheet(
                          context: context,
                          controller: controller,
                          recordId: filtered[i].id,
                        ),
                        onEdit: () => showApplicationFormDialog(
                          context: context,
                          controller: controller,
                          existing: filtered[i],
                        ),
                        onDelete: () => confirmDeleteApplication(
                          context: context,
                          controller: controller,
                          record: filtered[i],
                        ),
                      ),
                      if (i < filtered.length - 1) const SizedBox(height: 12),
                    ],
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
