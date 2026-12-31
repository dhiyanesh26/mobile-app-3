import 'package:material_ui/material_ui.dart';

import '../models/safety_models.dart';
import '../providers/checksafe_controller.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.controller});

  final CheckSafeController controller;

  Future<void> _deleteEntry(BuildContext context, CheckLogEntry entry) async {
    final removed = await controller.deleteLog(entry.id);
    if (removed != null && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Removed "${removed.checklistTitle}" log'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => controller.restoreLog(removed),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final logs = controller.logs;

    return Scaffold(
      appBar: AppBar(title: const Text('Verification History')),
      body: logs.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.history_toggle_off_rounded,
                      size: 52,
                      color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No saved checks yet',
                      style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Open any checklist and tap "Save check to history" to build your log.',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              itemCount: logs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final entry = logs[index];
                final status = entry.resultStatus;
                final accent = switch (status) {
                  InspectionResultStatus.safe => AppTheme.safeGreen,
                  InspectionResultStatus.needsAttention => AppTheme.warningAmber,
                  InspectionResultStatus.critical => AppTheme.criticalRed,
                };

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(entry.category.icon, color: accent, size: 21),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.checklistTitle,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    FormatUtils.shortDateTime(entry.completedAt),
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete log',
                              onPressed: () => _deleteEntry(context, entry),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        if (entry.summary.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            entry.summary,
                            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _InfoPill(
                              label: status.label,
                              color: accent,
                            ),
                            const SizedBox(width: 8),
                            _InfoPill(
                              label: '${entry.passedCount}/${entry.totalCount} passed',
                              color: colors.primary,
                            ),
                            const Spacer(),
                            Text(
                              '${entry.scorePercent}%',
                              style: textTheme.titleMedium?.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
