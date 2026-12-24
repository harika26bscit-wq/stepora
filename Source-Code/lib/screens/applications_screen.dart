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
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = widget.controller;
    final filtered = controller.filteredRecords;
    final selected = controller.selectedFilter;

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
                          'Applications',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Filter, search, and manage every saved record in one place.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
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
              TextField(
                controller: _searchController,
                onChanged: controller.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search by title, organization, or next step...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: controller.searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            controller.setSearchQuery('');
                          },
                          icon: const Icon(Icons.close_rounded),
                        ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilterChip(
                    avatar: Icon(
                      Icons.layers_outlined,
                      size: 16,
                      color: context.statusPalette.totalAccent,
                    ),
                    label: Text('Total (${controller.totalCount})'),
                    selected: selected == null,
                    selectedColor: context.statusPalette.totalSurface,
                    onSelected: (_) => controller.setFilter(null),
                  ),
                  for (final status in ApplicationStatus.values)
                    FilterChip(
                      avatar: Icon(
                        status.icon,
                        size: 16,
                        color: context.statusPalette.accentFor(status),
                      ),
                      label: Text(
                        '${status.label} (${controller.countForStatus(status)})',
                      ),
                      selected: selected == status,
                      selectedColor: context.statusPalette.surfaceFor(status),
                      side: BorderSide(
                        color: selected == status
                            ? context.statusPalette.accentFor(status)
                            : theme.colorScheme.outlineVariant,
                      ),
                      onSelected: (_) => controller.setFilter(status),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              if (filtered.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 32,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No matching applications found.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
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
