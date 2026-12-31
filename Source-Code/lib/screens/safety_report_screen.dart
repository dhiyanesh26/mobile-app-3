import 'package:material_ui/material_ui.dart';

import '../models/safety_models.dart';
import '../providers/checksafe_controller.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';

class SafetyReportScreen extends StatelessWidget {
  const SafetyReportScreen({
    super.key,
    required this.controller,
    required this.onOpenChecklist,
  });

  final CheckSafeController controller;
  final ValueChanged<SafetyChecklist> onOpenChecklist;

  Color _statusColor(InspectionResultStatus status) {
    switch (status) {
      case InspectionResultStatus.safe:
        return AppTheme.safeGreen;
      case InspectionResultStatus.needsAttention:
        return AppTheme.warningAmber;
      case InspectionResultStatus.critical:
        return AppTheme.criticalRed;
    }
  }

  Color _priorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppTheme.criticalRed;
      case TaskPriority.medium:
        return AppTheme.warningAmber;
      case TaskPriority.low:
        return AppTheme.safeGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;

        final logs = controller.logs;
        final safeCount = logs
            .where((e) => e.resultStatus == InspectionResultStatus.safe)
            .length;
        final attentionCount = logs
            .where((e) => e.resultStatus == InspectionResultStatus.needsAttention)
            .length;
        final criticalCount = logs
            .where((e) => e.resultStatus == InspectionResultStatus.critical)
            .length;

        final completedTasks = <({SafetyChecklist checklist, CheckItem item})>[];
        final pendingActions = <({SafetyChecklist checklist, CheckItem item})>[];

        for (final list in controller.checklists) {
          for (final item in list.items) {
            if (item.isChecked) {
              completedTasks.add((checklist: list, item: item));
            } else {
              pendingActions.add((checklist: list, item: item));
            }
          }
        }

        // Sort pending actions by High -> Medium -> Low priority.
        pendingActions.sort(
          (a, b) => a.item.priority.index.compareTo(b.item.priority.index),
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Safety Report')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              // Overall readiness & report summary
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F766E), Color(0xFF0284C7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Workplace Safety Summary',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Overall readiness ${controller.overallScorePercent}% • ${logs.length} inspections recorded',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.86),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _HeroStat(
                            label: 'Inspections',
                            value: '${logs.length}',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _HeroStat(
                            label: 'Completed',
                            value: '${completedTasks.length}',
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _HeroStat(
                            label: 'Pending',
                            value: '${pendingActions.length}',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // 1. Inspection Results
              Text(
                'Inspection Results',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _StatusTile(
                      label: 'Safe',
                      count: safeCount,
                      color: AppTheme.safeGreen,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatusTile(
                      label: 'Needs Attention',
                      count: attentionCount,
                      color: AppTheme.warningAmber,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatusTile(
                      label: 'Critical',
                      count: criticalCount,
                      color: AppTheme.criticalRed,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (logs.isEmpty)
                const _EmptySectionCard(message: 'No inspection results recorded yet.')
              else
                Card(
                  child: Column(
                    children: [
                      for (int i = 0; i < logs.take(3).length; i++) ...[
                        _InspectionResultRow(
                          entry: logs[i],
                          accent: _statusColor(logs[i].resultStatus),
                        ),
                        if (i < logs.take(3).length - 1)
                          Divider(
                            height: 1,
                            color: colors.outlineVariant.withValues(alpha: 0.4),
                          ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 22),

              // 2. Pending Actions
              Text(
                'Pending Actions (${pendingActions.length})',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              if (pendingActions.isEmpty)
                const _EmptySectionCard(message: 'All safety actions are completed!')
              else
                Card(
                  child: Column(
                    children: [
                      for (int i = 0; i < pendingActions.length; i++) ...[
                        ListTile(
                          onTap: () => onOpenChecklist(pendingActions[i].checklist),
                          leading: Icon(
                            pendingActions[i].item.isFlagged
                                ? Icons.flag_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: _priorityColor(pendingActions[i].item.priority),
                          ),
                          title: Text(
                            pendingActions[i].item.title,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(pendingActions[i].checklist.title),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _priorityColor(pendingActions[i].item.priority)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              pendingActions[i].item.priority.label,
                              style: TextStyle(
                                color: _priorityColor(pendingActions[i].item.priority),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                        if (i < pendingActions.length - 1)
                          Divider(
                            height: 1,
                            color: colors.outlineVariant.withValues(alpha: 0.4),
                          ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 22),

              // 3. Completed Tasks
              Text(
                'Completed Tasks (${completedTasks.length})',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              if (completedTasks.isEmpty)
                const _EmptySectionCard(message: 'No completed tasks yet.')
              else
                Card(
                  child: Column(
                    children: [
                      for (int i = 0; i < completedTasks.length; i++) ...[
                        ListTile(
                          onTap: () => onOpenChecklist(completedTasks[i].checklist),
                          leading: const Icon(
                            Icons.check_circle_rounded,
                            color: AppTheme.safeGreen,
                          ),
                          title: Text(
                            completedTasks[i].item.title,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(completedTasks[i].checklist.title),
                        ),
                        if (i < completedTasks.length - 1)
                          Divider(
                            height: 1,
                            color: colors.outlineVariant.withValues(alpha: 0.4),
                          ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _InspectionResultRow extends StatelessWidget {
  const _InspectionResultRow({
    required this.entry,
    required this.accent,
  });

  final CheckLogEntry entry;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(entry.category.icon, color: accent),
      title: Text(
        entry.checklistTitle,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
      ),
      subtitle: Text(
        '${entry.resultStatus.label} • ${FormatUtils.relativeTime(entry.completedAt)}',
      ),
      trailing: Text(
        '${entry.scorePercent}%',
        style: TextStyle(
          color: accent,
          fontWeight: FontWeight.w800,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _EmptySectionCard extends StatelessWidget {
  const _EmptySectionCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}
