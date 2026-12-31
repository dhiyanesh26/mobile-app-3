import 'package:material_ui/material_ui.dart';

import '../models/safety_models.dart';
import '../providers/checksafe_controller.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../widgets/checklist_card.dart';
import '../widgets/checksafe_logo.dart';
import '../widgets/safety_score_card.dart';
import '../widgets/stat_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onOpenChecks,
    required this.onOpenHistory,
    required this.onOpenChecklist,
  });

  final CheckSafeController controller;
  final VoidCallback onOpenChecks;
  final VoidCallback onOpenHistory;
  final ValueChanged<SafetyChecklist> onOpenChecklist;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final priorityLists = controller.checklists.take(3).toList();
    final recentLogs = controller.logs.take(3).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const CheckSafeLogo(size: 28, showGlow: false),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CheckSafe',
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        height: 1.05,
                      ),
                    ),
                    Text(
                      'Daily safety & readiness',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => controller.setThemeMode(
                  isDark ? ThemeMode.light : ThemeMode.dark,
                ),
                tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SafetyScoreCard(
            scorePercent: controller.overallScorePercent,
            completedCount: controller.completedItemsCount,
            totalCount: controller.totalItemsCount,
            flaggedCount: controller.flaggedItemsCount,
            onStartCheck: onOpenChecks,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  icon: Icons.check_circle_rounded,
                  label: 'Verified',
                  value: '${controller.completedItemsCount}',
                  accentColor: AppTheme.safeGreen,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  icon: Icons.pending_actions_rounded,
                  label: 'Pending',
                  value: '${controller.pendingItemsCount}',
                  accentColor: AppTheme.secondaryAccent,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  icon: Icons.flag_rounded,
                  label: 'Flagged',
                  value: '${controller.flaggedItemsCount}',
                  accentColor: AppTheme.warningAmber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text(
                'Active Checklists',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onOpenChecks,
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final checklist in priorityLists) ...[
            ChecklistCard(
              checklist: checklist,
              onTap: () => onOpenChecklist(checklist),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Recent Activity',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onOpenHistory,
                child: const Text('View logs'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (recentLogs.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Icon(Icons.history_rounded, color: colors.onSurfaceVariant),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'No verification logs yet. Complete a check to record it here.',
                        style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (int i = 0; i < recentLogs.length; i++) ...[
                    _RecentLogRow(entry: recentLogs[i]),
                    if (i < recentLogs.length - 1)
                      Divider(
                        height: 1,
                        indent: 64,
                        color: colors.outlineVariant.withValues(alpha: 0.4),
                      ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _RecentLogRow extends StatelessWidget {
  const _RecentLogRow({required this.entry});

  final CheckLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final accent = entry.isAllClear ? AppTheme.safeGreen : AppTheme.warningAmber;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              entry.isAllClear ? Icons.task_alt_rounded : Icons.error_outline_rounded,
              size: 20,
              color: accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.checklistTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${entry.passedCount}/${entry.totalCount} passed • ${FormatUtils.relativeTime(entry.completedAt)}',
                  style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${entry.scorePercent}%',
            style: textTheme.titleSmall?.copyWith(
              color: accent,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
