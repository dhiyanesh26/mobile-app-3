import 'package:material_ui/material_ui.dart';

import '../models/safety_models.dart';
import '../providers/checksafe_controller.dart';
import '../widgets/checklist_card.dart';

class ChecksScreen extends StatefulWidget {
  const ChecksScreen({
    super.key,
    required this.controller,
    required this.onOpenChecklist,
  });

  final CheckSafeController controller;
  final ValueChanged<SafetyChecklist> onOpenChecklist;

  @override
  State<ChecksScreen> createState() => _ChecksScreenState();
}

class _ChecksScreenState extends State<ChecksScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showCreateChecklistSheet(BuildContext context) async {
    final created = await showModalBottomSheet<SafetyChecklist>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => _CreateChecklistSheet(controller: widget.controller),
    );

    if (created != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Created "${created.title}"')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final items = widget.controller.filteredChecklists;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Checklists'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateChecklistSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New check'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: TextField(
              controller: _searchController,
              onChanged: widget.controller.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search checklists or categories...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: widget.controller.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          widget.controller.setSearchQuery('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: CheckFilter.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = CheckFilter.values[index];
                final isSelected = widget.controller.activeFilter == filter;
                return FilterChip(
                  label: Text(filter.label),
                  selected: isSelected,
                  onSelected: (_) => widget.controller.setFilter(filter),
                  showCheckmark: false,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 48,
                            color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No matching checklists',
                            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Try another filter or create a custom safety checklist.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final checklist = items[index];
                      return ChecklistCard(
                        checklist: checklist,
                        onTap: () => widget.onOpenChecklist(checklist),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _CreateChecklistSheet extends StatefulWidget {
  const _CreateChecklistSheet({required this.controller});

  final CheckSafeController controller;

  @override
  State<_CreateChecklistSheet> createState() => _CreateChecklistSheetState();
}

class _CreateChecklistSheetState extends State<_CreateChecklistSheet> {
  final _titleController = TextEditingController();
  final _subtitleController = TextEditingController();
  final _itemsController = TextEditingController();
  SafetyCategory _category = SafetyCategory.personal;
  String? _error;

  @override
  void dispose() {
    _titleController.dispose();
    _subtitleController.dispose();
    _itemsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final items = _itemsController.text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (title.isEmpty) {
      setState(() => _error = 'Please enter a checklist title.');
      return;
    }
    if (items.isEmpty) {
      setState(() => _error = 'Add at least one check item (one per line).');
      return;
    }

    final created = await widget.controller.createChecklist(
      title: title,
      subtitle: _subtitleController.text,
      category: _category,
      itemTitles: items,
    );

    if (mounted) {
      Navigator.of(context).pop(created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Create Safety Checklist',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Evening Walk Safety',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _subtitleController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Short description (optional)',
                hintText: 'e.g. Quick routine before heading out',
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Category',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: SafetyCategory.values.map((category) {
                return ChoiceChip(
                  avatar: Icon(category.icon, size: 16),
                  label: Text(category.label),
                  selected: _category == category,
                  onSelected: (_) => setState(() => _category = category),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _itemsController,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Check items (one per line)',
                hintText: 'Share live location\nWear reflective gear\nCarry ID & charged phone',
                alignLabelWithHint: true,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: TextStyle(color: colors.error, fontWeight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.check_rounded),
              label: const Text('Create checklist'),
            ),
          ],
        ),
      ),
    );
  }
}
