import 'package:material_ui/material_ui.dart';

import '../providers/checksafe_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    this.onSignOut,
  });

  final CheckSafeController controller;
  final VoidCallback? onSignOut;

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'This restores the default CheckSafe checklists and history logs on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await controller.resetDemoData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Default CheckSafe data restored')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Guide')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Text(
            'Appearance',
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
                    'App Theme',
                    style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_rounded, size: 18),
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_rounded, size: 18),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_rounded, size: 18),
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
          const SizedBox(height: 22),
          Text(
            'Safety Tips',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          const _TipCard(
            icon: Icons.bolt_rounded,
            title: 'Keep routines short',
            body: 'Focus each checklist on 4–6 high-impact steps so checks are fast and consistent.',
          ),
          const SizedBox(height: 10),
          const _TipCard(
            icon: Icons.flag_rounded,
            title: 'Flag issues immediately',
            body: 'Use the flag button to highlight items needing repair, refill, or follow-up.',
          ),
          const SizedBox(height: 10),
          const _TipCard(
            icon: Icons.offline_pin_rounded,
            title: 'Offline-first privacy',
            body: 'All CheckSafe checklists and verification logs are stored locally on your device.',
          ),
          const SizedBox(height: 22),
          Text(
            'Data & About',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                if (controller.userEmail != null) ...[
                  ListTile(
                    leading: Icon(Icons.person_outline_rounded, color: colors.primary),
                    title: Text(controller.userName ?? 'Signed In'),
                    subtitle: Text(
                      [
                        controller.userEmail!,
                        if (controller.userPhone != null &&
                            controller.userPhone!.isNotEmpty)
                          controller.userPhone!,
                      ].join(' • '),
                    ),
                  ),
                  Divider(height: 1, color: colors.outlineVariant.withValues(alpha: 0.4)),
                ],
                ListTile(
                  leading: Icon(Icons.checklist_rounded, color: colors.primary),
                  title: const Text('Local Storage Summary'),
                  subtitle: Text(
                    '${controller.checklists.length} checklists • ${controller.logs.length} history logs',
                  ),
                ),
                Divider(height: 1, color: colors.outlineVariant.withValues(alpha: 0.4)),
                ListTile(
                  leading: Icon(Icons.restart_alt_rounded, color: colors.error),
                  title: const Text('Reset Demo Data'),
                  subtitle: const Text('Restore default starter checklists and logs'),
                  onTap: () => _confirmReset(context),
                ),
                if (onSignOut != null) ...[
                  Divider(height: 1, color: colors.outlineVariant.withValues(alpha: 0.4)),
                  ListTile(
                    leading: Icon(Icons.logout_rounded, color: colors.primary),
                    title: const Text('Sign Out'),
                    subtitle: const Text('Return to the CheckSafe login screen'),
                    onTap: onSignOut,
                  ),
                ],
                Divider(height: 1, color: colors.outlineVariant.withValues(alpha: 0.4)),
                ListTile(
                  leading: Icon(Icons.verified_user_rounded, color: colors.primary),
                  title: const Text('CheckSafe'),
                  subtitle: const Text('Version 1.0.0 • Material 3'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: colors.primaryContainer.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: colors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    body,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
