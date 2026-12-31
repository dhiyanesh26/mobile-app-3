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
    required this.onOpenInspection,
    required this.onOpenEmergencyGuide,
    required this.onOpenChecks,
    required this.onOpenSafetyTips,
    required this.onOpenProfile,
    required this.onOpenHistory,
    required this.onOpenChecklist,
  });

  final CheckSafeController controller;
  final VoidCallback onOpenInspection;
  final VoidCallback onOpenEmergencyGuide;
  final VoidCallback onOpenChecks;
  final VoidCallback onOpenSafetyTips;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenHistory;
  final ValueChanged<SafetyChecklist> onOpenChecklist;

  String _greetingName() {
    final name = controller.userName?.trim() ?? '';
    if (name.isNotEmpty) return name;

    final email = controller.userEmail?.trim() ?? '';
    if (email.contains('@')) {
      final local =
          email.split('@').first.replaceAll(RegExp(r'[._-]+'), ' ').trim();
      if (local.isNotEmpty) {
        return local
            .split(RegExp(r'\s+'))
            .map(
              (part) =>
                  part[0].toUpperCase() + part.substring(1).toLowerCase(),
            )
            .join(' ');
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final priorityLists = controller.checklists.take(2).toList();
    final recentLogs = controller.logs.take(3).toList();
    final greetingName = _greetingName();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          // Top branded bar with theme toggle & profile shortcut
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const CheckSafeLogo(size: 26, showGlow: false),
              ),
              const SizedBox(width: 10),
              Text(
                'CheckSafe',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                ),
              ),
              const Spacer(),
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
              const SizedBox(width: 6),
              IconButton.filledTonal(
                onPressed: onOpenProfile,
                tooltip: 'Open profile',
                icon: const Icon(Icons.person_outline_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Prominent personalized welcome message at the top of the dashboard
          Text(
            greetingName.isNotEmpty
                ? 'Welcome, $greetingName!'
                : 'Welcome to CheckSafe!',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Your workplace safety partner — ready for today\'s checks.',
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),

          // Hero readiness score card
          SafetyScoreCard(
            scorePercent: controller.overallScorePercent,
            completedCount: controller.completedItemsCount,
            totalCount: controller.totalItemsCount,
            flaggedCount: controller.flaggedItemsCount,
            onStartCheck: onOpenInspection,
          ),
          const SizedBox(height: 16),

          // Quick summary KPI row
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

          // Main 5 dashboard options: 2x2 grid + sleek Profile row
          Text(
            'Quick Access',
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DashboardActionTile(
                  icon: Icons.health_and_safety_rounded,
                  title: 'Safety Inspection',
                  subtitle: '${controller.flaggedItemsCount} flagged items',
                  accentColor: const Color(0xFF0F766E),
                  onTap: onOpenInspection,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DashboardActionTile(
                  icon: Icons.emergency_rounded,
                  title: 'Emergency Guide',
                  subtitle: 'Offline response steps',
                  accentColor: AppTheme.criticalRed,
                  onTap: onOpenEmergencyGuide,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _DashboardActionTile(
                  icon: Icons.checklist_rounded,
                  title: 'Checklist',
                  subtitle: '${controller.checklists.length} active routines',
                  accentColor: AppTheme.secondaryAccent,
                  onTap: onOpenChecks,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DashboardActionTile(
                  icon: Icons.lightbulb_rounded,
                  title: 'Safety Tips',
                  subtitle: 'Daily best practices',
                  accentColor: AppTheme.warningAmber,
                  onTap: onOpenSafetyTips,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ProfileActionBanner(
            name: controller.userName ?? 'Your Profile',
            subtitle: controller.userEmail ?? 'View account details & safety stats',
            onTap: onOpenProfile,
          ),
          const SizedBox(height: 24),

          // Active checklists preview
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

          // Recent activity preview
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

class _DashboardActionTile extends StatelessWidget {
  const _DashboardActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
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
                      color: accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, color: accentColor, size: 22),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileActionBanner extends StatelessWidget {
  const _ProfileActionBanner({
    required this.name,
    required this.subtitle,
    required this.onTap,
  });

  final String name;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Color(0xFF6366F1),
                  size: 23,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Profile',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$name • $subtitle',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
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
