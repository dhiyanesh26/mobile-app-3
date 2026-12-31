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

  Future<void> _showTaskDialog(
    BuildContext context, {
    CheckItem? existingItem,
  }) async {
    final isEditing = existingItem != null;
    final result =
        await showDialog<({String title, String note, TaskPriority priority})>(
      context: context,
      builder: (context) => _TaskEditorDialog(
        dialogTitle: isEditing ? 'Edit safety task' : 'Add safety task',
        confirmLabel: isEditing ? 'Save' : 'Add',
        initialTitle: existingItem?.title ?? '',
        initialNote: existingItem?.note ?? '',
        initialPriority: existingItem?.priority ?? TaskPriority.medium,
      ),
    );

    if (result == null) return;

    if (isEditing) {
      await controller.updateItem(
        checklistId,
        existingItem.id,
        result.title,
        note: result.note,
        priority: result.priority,
      );
    } else {
      await controller.addItem(
        checklistId,
        result.title,
        note: result.note,
        priority: result.priority,
      );
    }
  }

  Future<void> _deleteTask(BuildContext context, CheckItem item) async {
    await controller.deleteItem(checklistId, item.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Deleted "${item.title}"')),
        );
    }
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
                tooltip: 'Add task',
                onPressed: () => _showTaskDialog(context),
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
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showTaskDialog(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add task'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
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
              if (checklist.items.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.checklist_rounded,
                          size: 40,
                          color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No safety tasks yet',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap "Add task" to create your first follow-up action.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                for (final item in checklist.items) ...[
                  _CheckItemTile(
                    item: item,
                    onToggleCheck: () =>
                        controller.toggleItemCheck(checklist.id, item.id),
                    onToggleFlag: () =>
                        controller.toggleItemFlag(checklist.id, item.id),
                    onEdit: () => _showTaskDialog(context, existingItem: item),
                    onDelete: () => _deleteTask(context, item),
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
    required this.onEdit,
    required this.onDelete,
  });

  final CheckItem item;
  final VoidCallback onToggleCheck;
  final VoidCallback onToggleFlag;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onToggleCheck,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 10),
          child: Row(
            children: [
              Checkbox(
                value: item.isChecked,
                onChanged: (_) => onToggleCheck(),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              ),
              const SizedBox(width: 2),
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
                    const SizedBox(height: 6),
                    _PriorityPill(priority: item.priority),
                  ],
                ),
              ),
              IconButton(
                tooltip: item.isFlagged ? 'Remove flag' : 'Flag issue',
                onPressed: onToggleFlag,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  item.isFlagged ? Icons.flag_rounded : Icons.outlined_flag_rounded,
                  size: 20,
                  color: item.isFlagged ? AppTheme.warningAmber : colors.onSurfaceVariant,
                ),
              ),
              IconButton(
                tooltip: 'Edit task',
                onPressed: onEdit,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
              ),
              IconButton(
                tooltip: 'Delete task',
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: colors.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityPill extends StatelessWidget {
  const _PriorityPill({required this.priority});

  final TaskPriority priority;

  @override
  Widget build(BuildContext context) {
    final color = switch (priority) {
      TaskPriority.high => AppTheme.criticalRed,
      TaskPriority.medium => AppTheme.warningAmber,
      TaskPriority.low => AppTheme.safeGreen,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${priority.label} Priority',
        style: TextStyle(
          color: color,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _TaskEditorDialog extends StatefulWidget {
  const _TaskEditorDialog({
    required this.dialogTitle,
    required this.confirmLabel,
    required this.initialTitle,
    required this.initialNote,
    required this.initialPriority,
  });

  final String dialogTitle;
  final String confirmLabel;
  final String initialTitle;
  final String initialNote;
  final TaskPriority initialPriority;

  @override
  State<_TaskEditorDialog> createState() => _TaskEditorDialogState();
}

class _TaskEditorDialogState extends State<_TaskEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _noteController;
  late TaskPriority _priority;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle);
    _noteController = TextEditingController(text: widget.initialNote);
    _priority = widget.initialPriority;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.dialogTitle),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Task title'),
              validator: (v) =>
                  (v?.trim().isEmpty ?? true) ? 'Enter a task title' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Follow-up note (optional)',
              ),
            ),
            const SizedBox(height: 14),
            SegmentedButton<TaskPriority>(
              segments: const [
                ButtonSegment(value: TaskPriority.high, label: Text('High')),
                ButtonSegment(value: TaskPriority.medium, label: Text('Medium')),
                ButtonSegment(value: TaskPriority.low, label: Text('Low')),
              ],
              selected: {_priority},
              onSelectionChanged: (selection) =>
                  setState(() => _priority = selection.first),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.of(context).pop((
                title: _titleController.text.trim(),
                note: _noteController.text.trim(),
                priority: _priority,
              ));
            }
          },
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
