import 'package:material_ui/material_ui.dart';

import '../providers/checksafe_controller.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    this.onSignOut,
    this.onOpenHistory,
    this.onOpenReport,
    this.onOpenSettings,
    this.isTab = false,
  });

  final CheckSafeController controller;
  final VoidCallback? onSignOut;
  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenReport;
  final VoidCallback? onOpenSettings;
  final bool isTab;

  String _initials(String nameOrEmail) {
    final trimmed = nameOrEmail.trim();
    if (trimmed.isEmpty) return 'CS';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        final textTheme = Theme.of(context).textTheme;
        final displayName = (controller.userName?.isNotEmpty ?? false)
            ? controller.userName!
            : 'CheckSafe Member';
        final email = controller.userEmail ?? 'Not signed in';
        final phone = (controller.userPhone?.isNotEmpty ?? false)
            ? controller.userPhone!
            : 'Not added';

        return Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              // User identity card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 38,
                        backgroundColor: colors.primaryContainer,
                        child: Text(
                          _initials(
                            controller.userName ?? controller.userEmail ?? 'CS',
                          ),
                          style: textTheme.headlineSmall?.copyWith(
                            color: colors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        displayName,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Quick safety stats row
              Row(
                children: [
                  Expanded(
                    child: _ProfileStatCard(
                      label: 'Readiness',
                      value: '${controller.overallScorePercent}%',
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileStatCard(
                      label: 'Verified',
                      value: '${controller.completedItemsCount}',
                      color: AppTheme.safeGreen,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileStatCard(
                      label: 'Logs',
                      value: '${controller.logs.length}',
                      color: AppTheme.secondaryAccent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Contact & workspace details
              Text(
                'Account Details',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.person_outline_rounded, color: colors.primary),
                      title: const Text('Full Name'),
                      subtitle: Text(displayName),
                    ),
                    Divider(
                      height: 1,
                      color: colors.outlineVariant.withValues(alpha: 0.4),
                    ),
                    ListTile(
                      leading: Icon(Icons.email_outlined, color: colors.primary),
                      title: const Text('Email'),
                      subtitle: Text(email),
                    ),
                    Divider(
                      height: 1,
                      color: colors.outlineVariant.withValues(alpha: 0.4),
                    ),
                    ListTile(
                      leading: Icon(Icons.phone_outlined, color: colors.primary),
                      title: const Text('Phone Number'),
                      subtitle: Text(phone),
                    ),
                  ],
                ),
              ),
              // 2. App Settings
              Text(
                'App Settings',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Theme Mode',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_rounded, size: 17),
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_rounded, size: 17),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_rounded, size: 17),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {controller.themeMode},
                        onSelectionChanged: (selection) {
                          controller.setThemeMode(selection.first);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (onOpenHistory != null ||
                  onOpenReport != null ||
                  onOpenSettings != null) ...[
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: [
                      if (onOpenHistory != null)
                        ListTile(
                          leading: Icon(Icons.history_rounded, color: colors.primary),
                          title: const Text('Inspection History'),
                          subtitle: Text('${controller.logs.length} saved inspections'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: onOpenHistory,
                        ),
                      if (onOpenReport != null) ...[
                        Divider(
                          height: 1,
                          color: colors.outlineVariant.withValues(alpha: 0.4),
                        ),
                        ListTile(
                          leading: Icon(Icons.assessment_rounded, color: colors.primary),
                          title: const Text('Safety Report'),
                          subtitle: const Text('Results, completed tasks & pending actions'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: onOpenReport,
                        ),
                      ],
                      if (onOpenSettings != null) ...[
                        Divider(
                          height: 1,
                          color: colors.outlineVariant.withValues(alpha: 0.4),
                        ),
                        ListTile(
                          leading: Icon(Icons.tune_rounded, color: colors.primary),
                          title: const Text('Settings & Guide'),
                          subtitle: const Text('Reset demo data & app info'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: onOpenSettings,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),

              // 3. Help Section
              Text(
                'Help & Support',
                style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.help_outline_rounded, color: colors.primary),
                      title: const Text('How CheckSafe Works'),
                      subtitle: const Text(
                        'Run workplace inspections, flag hazards, and track follow-up tasks offline.',
                      ),
                    ),
                    Divider(
                      height: 1,
                      color: colors.outlineVariant.withValues(alpha: 0.4),
                    ),
                    ListTile(
                      leading: Icon(Icons.verified_user_outlined, color: colors.primary),
                      title: const Text('Privacy & Local Storage'),
                      subtitle: const Text(
                        'All checklists, logs, and profile details stay on your device.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 4. Logout Option
              if (onSignOut != null)
                OutlinedButton.icon(
                  onPressed: () {
                    if (!isTab) {
                      Navigator.of(context).pop();
                    }
                    onSignOut!();
                  },
                  icon: Icon(Icons.logout_rounded, color: colors.error),
                  label: Text(
                    'Logout',
                    style: TextStyle(color: colors.error),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Text(
              value,
              style: textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
