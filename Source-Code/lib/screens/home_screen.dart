import 'package:material_ui/material_ui.dart';

import '../models/safety_models.dart';
import '../providers/checksafe_controller.dart';
import '../theme/app_theme.dart';
import '../utils/format_utils.dart';
import '../widgets/checklist_card.dart';
import '../widgets/checksafe_logo.dart';
import '../widgets/safety_score_card.dart';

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

          // Prominent totals: Completed Inspections & Pending Safety Actions
          Row(
            children: [
              Expanded(
                child: _SummaryMetricCard(
                  icon: Icons.verified_rounded,
                  label: 'Completed Inspections',
                  value: '${controller.completedInspectionsCount}',
                  subtitle: 'All-clear saved runs',
                  accentColor: AppTheme.safeGreen,
                  onTap: onOpenHistory,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryMetricCard(
                  icon: Icons.assignment_late_rounded,
                  label: 'Pending Safety Actions',
                  value: '${controller.pendingSafetyActionsCount}',
                  subtitle: controller.flaggedItemsCount > 0
                      ? '${controller.flaggedItemsCount} flagged for review'
                      : 'Items left to verify',
                  accentColor: AppTheme.warningAmber,
                  onTap: onOpenInspection,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Main 5 dashboard options: vibrant color-coded feature cards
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
                  watermarkIcon: Icons.verified_user_outlined,
                  title: 'Safety Inspection',
                  subtitle: 'Inspect work areas',
                  badgeLabel: controller.flaggedItemsCount > 0
                      ? '${controller.flaggedItemsCount} flagged'
                      : 'All clear',
                  gradientColors: isDark
                      ? const [Color(0xFF115E59), Color(0xFF0F766E)]
                      : const [Color(0xFF0F766E), Color(0xFF10B981)],
                  onTap: onOpenInspection,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DashboardActionTile(
                  icon: Icons.emergency_rounded,
                  watermarkIcon: Icons.local_fire_department_outlined,
                  title: 'Emergency Guide',
                  subtitle: 'Offline action steps',
                  badgeLabel: '5 protocols',
                  gradientColors: isDark
                      ? const [Color(0xFF991B1B), Color(0xFFDC2626)]
                      : const [Color(0xFFB91C1C), Color(0xFFEF4444)],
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
                  icon: Icons.fact_check_rounded,
                  watermarkIcon: Icons.checklist_rounded,
                  title: 'Checklist',
                  subtitle: 'Daily safety routines',
                  badgeLabel: '${controller.checklists.length} active',
                  gradientColors: isDark
                      ? const [Color(0xFF075985), Color(0xFF0284C7)]
                      : const [Color(0xFF0369A1), Color(0xFF0EA5E9)],
                  onTap: onOpenChecks,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DashboardActionTile(
                  icon: Icons.tips_and_updates_rounded,
                  watermarkIcon: Icons.lightbulb_outline_rounded,
                  title: 'Safety Tips',
                  subtitle: 'Smart best practices',
                  badgeLabel: '8 tips',
                  gradientColors: isDark
                      ? const [Color(0xFF92400E), Color(0xFFD97706)]
                      : const [Color(0xFFB45309), Color(0xFFF59E0B)],
                  onTap: onOpenSafetyTips,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ProfileActionBanner(
            name: controller.userName ?? 'Your Profile',
            subtitle: controller.userEmail ?? 'View account details & safety stats',
            isDark: isDark,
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

class _SummaryMetricCard extends StatelessWidget {
  const _SummaryMetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.accentColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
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
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 22, color: accentColor),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: textTheme.headlineMedium?.copyWith(
                  color: accentColor,
                  fontWeight: FontWeight.w800,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.2,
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

class _DashboardActionTile extends StatelessWidget {
  const _DashboardActionTile({
    required this.icon,
    required this.watermarkIcon,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.gradientColors,
    required this.onTap,
  });

  final IconData icon;
  final IconData watermarkIcon;
  final String title;
  final String subtitle;
  final String badgeLabel;
  final List<Color> gradientColors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withValues(alpha: isDark ? 0.32 : 0.24),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.white.withValues(alpha: 0.16),
          highlightColor: Colors.white.withValues(alpha: 0.08),
          child: Stack(
            children: [
              // Subtle decorative background icon
              Positioned(
                right: -14,
                bottom: -14,
                child: Transform.rotate(
                  angle: -0.18,
                  child: Icon(
                    watermarkIcon,
                    size: 82,
                    color: Colors.white.withValues(alpha: 0.12),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Icon(icon, color: Colors.white, size: 24),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.20),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badgeLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.86),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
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
    required this.isDark,
    required this.onTap,
  });

  final String name;
  final String subtitle;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final gradientColors = isDark
        ? const [Color(0xFF3730A3), Color(0xFF6D28D9)]
        : const [Color(0xFF4338CA), Color(0xFF7C3AED)];

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: gradientColors.first.withValues(alpha: isDark ? 0.32 : 0.24),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.white.withValues(alpha: 0.16),
          highlightColor: Colors.white.withValues(alpha: 0.08),
          child: Stack(
            children: [
              Positioned(
                right: 28,
                bottom: -18,
                child: Icon(
                  Icons.shield_outlined,
                  size: 84,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.28),
                        ),
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Profile',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.20),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'Account',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$name • $subtitle',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.88),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ],
                ),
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
    final status = entry.resultStatus;
    final accent = switch (status) {
      InspectionResultStatus.safe => AppTheme.safeGreen,
      InspectionResultStatus.needsAttention => AppTheme.warningAmber,
      InspectionResultStatus.critical => AppTheme.criticalRed,
    };
    final icon = switch (status) {
      InspectionResultStatus.safe => Icons.task_alt_rounded,
      InspectionResultStatus.needsAttention => Icons.warning_amber_rounded,
      InspectionResultStatus.critical => Icons.gpp_bad_rounded,
    };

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
              icon,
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
