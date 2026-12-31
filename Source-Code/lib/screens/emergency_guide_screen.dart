import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'emergency_contacts_screen.dart';

class EmergencyGuideScreen extends StatefulWidget {
  const EmergencyGuideScreen({super.key});

  @override
  State<EmergencyGuideScreen> createState() => _EmergencyGuideScreenState();
}

class _EmergencyGuideScreenState extends State<EmergencyGuideScreen> {
  String _selectedFilter = 'All';

  static const _filters = [
    'All',
    'Fire',
    'Medical',
    'Electrical',
    'Evacuation',
  ];

  static const _guides = [
    _EmergencyProtocol(
      filterKey: 'Fire',
      title: 'Fire Emergency',
      subtitle: 'Quick steps if you see fire or smoke',
      icon: Icons.local_fire_department_rounded,
      accent: Color(0xFFDC2626),
      steps: [
        _EmergencyStep(
          action: 'Raise the alarm',
          detail: 'Pull the nearest fire alarm and shout to warn everyone nearby.',
        ),
        _EmergencyStep(
          action: 'Call emergency services',
          detail: 'Dial 112 or 911 and share your exact floor and building area.',
        ),
        _EmergencyStep(
          action: 'Use an extinguisher only if safe',
          detail: 'For a tiny fire, use PASS: Pull pin, Aim low, Squeeze, Sweep.',
        ),
        _EmergencyStep(
          action: 'Stay low and leave',
          detail: 'Move under smoke, close doors behind you, and exit via stairs.',
        ),
        _EmergencyStep(
          action: 'Go to the assembly point',
          detail: 'Wait outside at the safe zone until authorities clear the site.',
        ),
      ],
      warning: 'Do NOT use elevators or re-enter the building until cleared.',
    ),
    _EmergencyProtocol(
      filterKey: 'Medical',
      title: 'Medical Emergency',
      subtitle: 'Simple first response for injury or illness',
      icon: Icons.medical_services_rounded,
      accent: Color(0xFF0284C7),
      steps: [
        _EmergencyStep(
          action: 'Check the scene',
          detail: 'Make sure the area is safe before stepping close to help.',
        ),
        _EmergencyStep(
          action: 'Call for medical help',
          detail: 'Dial 112 / 911 and clearly state your location and the issue.',
        ),
        _EmergencyStep(
          action: 'Alert the first-aider',
          detail: 'Send someone for the trained first-aider, first-aid kit, or AED.',
        ),
        _EmergencyStep(
          action: 'Comfort and monitor',
          detail: 'Keep the person calm, check breathing, and follow dispatcher tips.',
        ),
        _EmergencyStep(
          action: 'Stay until help arrives',
          detail: 'Keep a clear path so paramedics can reach the person quickly.',
        ),
      ],
      warning: 'Do NOT move a seriously injured person unless danger is immediate.',
    ),
    _EmergencyProtocol(
      filterKey: 'Electrical',
      title: 'Electrical Emergency',
      subtitle: 'Safe steps for shocks, sparks, or live wires',
      icon: Icons.bolt_rounded,
      accent: Color(0xFFD97706),
      steps: [
        _EmergencyStep(
          action: 'Stay at a safe distance',
          detail: 'Keep yourself and others away from live wires and wet floors.',
        ),
        _EmergencyStep(
          action: 'Cut the power safely',
          detail: 'Turn off the main breaker only if it is dry and safe to reach.',
        ),
        _EmergencyStep(
          action: 'Block off the area',
          detail: 'Mark the hazard zone so no one accidentally walks near it.',
        ),
        _EmergencyStep(
          action: 'Report the hazard',
          detail: 'Notify facilities, maintenance, or your site supervisor right away.',
        ),
        _EmergencyStep(
          action: 'Get medical care if shocked',
          detail: 'Call emergency services for any shock, burn, or fainting.',
        ),
      ],
      warning: 'Do NOT touch a person or metal object connected to live power.',
    ),
    _EmergencyProtocol(
      filterKey: 'Evacuation',
      title: 'Evacuation',
      subtitle: 'Clear steps to exit the building safely',
      icon: Icons.exit_to_app_rounded,
      accent: Color(0xFF0F766E),
      steps: [
        _EmergencyStep(
          action: 'Stop work immediately',
          detail: 'When the alarm sounds, pause your task and stay calm.',
        ),
        _EmergencyStep(
          action: 'Follow EXIT signs',
          detail: 'Walk briskly to the nearest marked exit and use the stairs.',
        ),
        _EmergencyStep(
          action: 'Help others nearby',
          detail: 'Guide visitors or coworkers who need assistance moving safely.',
        ),
        _EmergencyStep(
          action: 'Meet at the muster point',
          detail: 'Head directly to the outdoor assembly area away from exits.',
        ),
        _EmergencyStep(
          action: 'Complete headcount',
          detail: 'Check in with your safety warden and wait for the all-clear.',
        ),
      ],
      warning: 'Do NOT stop for belongings or go back inside until told it is safe.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final visibleGuides = _selectedFilter == 'All'
        ? _guides
        : _guides.where((g) => g.filterKey == _selectedFilter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency Guide')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          // Prominent offline emergency alert banner
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFB91C1C), Color(0xFFDC2626)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFDC2626).withValues(alpha: 0.24),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.emergency_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'In an active emergency',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Stay calm, follow the step-by-step instructions below, and call 112 / 911 immediately.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.5,
                          height: 1.38,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick reference contact summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quick Reference Numbers',
                    style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Expanded(
                        child: _NumberChip(
                          label: 'Global',
                          number: '112',
                          color: AppTheme.criticalRed,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _NumberChip(
                          label: 'US / CA',
                          number: '911',
                          color: AppTheme.secondaryAccent,
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _NumberChip(
                          label: 'India',
                          number: '112 / 108',
                          color: AppTheme.safeGreen,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Offline guide only — confirm your site-specific emergency desk number.',
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const EmergencyContactsScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.contact_phone_rounded, size: 18),
                    label: const Text('View All Workplace Contacts'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Quick filter chips for urgent access
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final filter = _filters[index];
                return FilterChip(
                  label: Text(filter),
                  selected: _selectedFilter == filter,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selectedFilter = filter),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Step-by-Step Instructions',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (_selectedFilter == 'All' || _selectedFilter == 'Evacuation') ...[
            const _EvacuationAssemblyCard(),
            const SizedBox(height: 14),
          ],
          for (final protocol in visibleGuides) ...[
            _ProtocolCard(protocol: protocol),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}

class _EmergencyStep {
  const _EmergencyStep({
    required this.action,
    required this.detail,
  });

  final String action;
  final String detail;
}

class _EmergencyProtocol {
  const _EmergencyProtocol({
    required this.filterKey,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.steps,
    required this.warning,
  });

  final String filterKey;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final List<_EmergencyStep> steps;
  final String warning;
}

class _ProtocolCard extends StatelessWidget {
  const _ProtocolCard({required this.protocol});

  final _EmergencyProtocol protocol;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Tinted category header strip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: protocol.accent.withValues(alpha: 0.10),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: protocol.accent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(protocol.icon, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        protocol.title,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        protocol.subtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: protocol.accent.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${protocol.steps.length} steps',
                    style: TextStyle(
                      color: protocol.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Always-visible numbered step-by-step timeline
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < protocol.steps.length; i++)
                  _StepTimelineRow(
                    stepNumber: i + 1,
                    isLast: i == protocol.steps.length - 1,
                    accent: protocol.accent,
                    step: protocol.steps[i],
                  ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.criticalRed.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.criticalRed.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.block_rounded,
                        size: 18,
                        color: AppTheme.criticalRed,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          protocol.warning,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppTheme.criticalRed,
                            fontWeight: FontWeight.w700,
                            height: 1.38,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepTimelineRow extends StatelessWidget {
  const _StepTimelineRow({
    required this.stepNumber,
    required this.isLast,
    required this.accent,
    required this.step,
  });

  final int stepNumber;
  final bool isLast;
  final Color accent;
  final _EmergencyStep step;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(color: accent.withValues(alpha: 0.45)),
                  ),
                  child: Text(
                    '$stepNumber',
                    style: TextStyle(
                      color: accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: accent.withValues(alpha: 0.22),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 8 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.action,
                    style: textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    step.detail,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      height: 1.38,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EvacuationAssemblyCard extends StatelessWidget {
  const _EvacuationAssemblyCard();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    const accent = Color(0xFF0F766E);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            color: accent.withValues(alpha: 0.12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.place_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Evacuation & Assembly Points',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Where to exit and gather safely during an alarm',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _AssemblyInfoRow(
                  icon: Icons.flag_rounded,
                  title: 'Primary Assembly Point — North Courtyard',
                  detail: '50m outside Main Entrance Gate A, clear of fire lanes.',
                  color: accent,
                ),
                const SizedBox(height: 12),
                _AssemblyInfoRow(
                  icon: Icons.alt_route_rounded,
                  title: 'Secondary Assembly Point — East Parking Lot',
                  detail: 'Use if North Courtyard is blocked by smoke or wind.',
                  color: AppTheme.secondaryAccent,
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Exit Instructions',
                        style: textTheme.labelLarge?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '• Follow green illuminated EXIT signs to the nearest stairwell.\n'
                        '• Keep right on stairs so emergency responders can pass.\n'
                        '• Never use elevators; assist visitors and colleagues.\n'
                        '• Report to your Floor Safety Warden for headcount.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AssemblyInfoRow extends StatelessWidget {
  const _AssemblyInfoRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                detail,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NumberChip extends StatelessWidget {
  const _NumberChip({
    required this.label,
    required this.number,
    required this.color,
  });

  final String label;
  final String number;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            number,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
