import 'package:material_ui/material_ui.dart';

import '../models/safety_models.dart';
import '../providers/checksafe_controller.dart';
import '../theme/app_theme.dart';

class ChecklistDetailScreen extends StatelessWidget {
  const ChecklistDetailScreen({
    super.key,
    required this.controller,
    required this.checklistId,
  });

  final CheckSafeController controller;
  final String checklistId;

  Future<void> _showAddItemDialog(BuildContext context) async {
    final titleController = TextEditingController();
    final noteController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add check item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Item title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Helper note (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.addItem(
        checklistId,
        titleController.text,
        note: noteController.text,
      );
    }

    titleController.dispose();
    noteController.dispose();
  }

  Future<void> _saveCheckRun(BuildContext context, SafetyChecklist checklist) async {
    final entry = await controller.recordCheckRun(checklist.id);
    if (entry != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Saved "${checklist.title}" — ${entry.scorePercent}% (${entry.passedCount}/${entry.totalCount})',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final checklist = controller.findById(checklistId);
        if (checklist == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Checklist')),
            body: const Center(child: Text('Checklist not found.')),
          );
        }

        final colors = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final progressColor = checklist.needsAttention
            ? AppTheme.warningAmber
            : checklist.isCompleted
                ? AppTheme.safeGreen
                : colors.primary;

        return Scaffold(
          appBar: AppBar(
            title: Text(checklist.title),
            actions: [
              IconButton(
                tooltip: 'Add item',
                onPressed: () => _showAddItemDialog(context),
                icon: const Icon(Icons.add_task_rounded),
              ),
              IconButton(
                tooltip: 'Reset checklist',
                onPressed: () async {
                  await controller.resetChecklist(checklist.id);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Checklist reset')),
                    );
                  }
                },
                icon: const Icon(Icons.restart_alt_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: colors.primaryContainer.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(checklist.category.icon, color: colors.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  checklist.category.label,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  checklist.subtitle,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${checklist.scorePercent}%',
                            style: textTheme.headlineSmall?.copyWith(
                              color: progressColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: checklist.progress,
                          minHeight: 8,
                          backgroundColor: colors.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${checklist.completedCount} verified • ${checklist.flaggedCount} flagged • ${checklist.totalCount} total',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Checklist Items',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              for (final item in checklist.items) ...[
                _CheckItemTile(
                  item: item,
                  onToggleCheck: () => controller.toggleItemCheck(checklist.id, item.id),
                  onToggleFlag: () => controller.toggleItemFlag(checklist.id, item.id),
                ),
                const SizedBox(height: 10),
              ],
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: FilledButton.icon(
                onPressed: () => _saveCheckRun(context, checklist),
                icon: const Icon(Icons.verified_rounded),
                label: const Text('Save check to history'),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CheckItemTile extends StatelessWidget {
  const _CheckItemTile({
    required this.item,
    required this.onToggleCheck,
    required this.onToggleFlag,
  });

  final CheckItem item;
  final VoidCallback onToggleCheck;
  final VoidCallback onToggleFlag;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggleCheck,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Checkbox(
                value: item.isChecked,
                onChanged: (_) => onToggleCheck(),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: item.isChecked ? TextDecoration.lineThrough : null,
                        color: item.isChecked ? colors.onSurfaceVariant : colors.onSurface,
                      ),
                    ),
                    if (item.note.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.note,
                        style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                tooltip: item.isFlagged ? 'Remove flag' : 'Flag issue',
                onPressed: onToggleFlag,
                icon: Icon(
                  item.isFlagged ? Icons.flag_rounded : Icons.outlined_flag_rounded,
                  color: item.isFlagged ? AppTheme.warningAmber : colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
