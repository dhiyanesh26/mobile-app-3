import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

class EmergencyGuideScreen extends StatelessWidget {
  const EmergencyGuideScreen({super.key});

  static const _guides = [
    _EmergencyProtocol(
      title: 'Fire & Evacuation',
      subtitle: 'Immediate steps when fire or smoke is detected',
      icon: Icons.local_fire_department_rounded,
      accent: Color(0xFFDC2626),
      steps: [
        'Pull the nearest fire alarm and alert people around you.',
        'Evacuate via the closest safe stairwell—never use elevators.',
        'Stay low if smoke is present and close doors behind you.',
        'Assemble at the designated muster point and wait for clearance.',
      ],
    ),
    _EmergencyProtocol(
      title: 'Medical Emergency',
      subtitle: 'First response for injury or sudden illness',
      icon: Icons.medical_services_rounded,
      accent: Color(0xFF0284C7),
      steps: [
        'Ensure the surrounding area is safe before approaching.',
        'Call emergency services and share the exact site location.',
        'Notify the trained workplace first-aider on duty.',
        'Stay calm, reassure the person, and apply only trained first aid.',
      ],
    ),
    _EmergencyProtocol(
      title: 'Electrical Hazard',
      subtitle: 'Handling shocks, sparks, or exposed wiring',
      icon: Icons.bolt_rounded,
      accent: Color(0xFFD97706),
      steps: [
        'Do NOT touch a person or equipment still connected to live power.',
        'Switch off the main breaker or disconnect the power source safely.',
        'Cordon off the area and keep bystanders clear.',
        'Report to facilities/maintenance and seek medical evaluation.',
      ],
    ),
    _EmergencyProtocol(
      title: 'Chemical Spill',
      subtitle: 'Containment and safe evacuation procedure',
      icon: Icons.science_rounded,
      accent: Color(0xFF7C3AED),
      steps: [
        'Alert nearby workers and evacuate the immediate spill zone.',
        'Avoid breathing fumes and never wipe unknown chemicals bare-handed.',
        'Consult the Safety Data Sheet (SDS) before taking action.',
        'Use the spill kit only if trained and wearing proper PPE.',
      ],
    ),
    _EmergencyProtocol(
      title: 'Earthquake / Shelter',
      subtitle: 'Drop, Cover, and Hold On protocol',
      icon: Icons.public_rounded,
      accent: Color(0xFF0F766E),
      steps: [
        'Drop to your hands and knees before shaking knocks you down.',
        'Take cover under a sturdy desk away from glass or shelves.',
        'Hold on until shaking stops completely.',
        'Evacuate carefully afterward and watch for falling debris.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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
                        'Move to safety first, then call your local emergency number (e.g., 112 / 911) and notify your supervisor.',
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
          const SizedBox(height: 20),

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
                  const SizedBox(height: 8),
                  Text(
                    'Offline guide only — confirm your site-specific emergency desk number.',
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'Response Protocols',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final protocol in _guides) ...[
            _ProtocolCard(protocol: protocol),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _EmergencyProtocol {
  const _EmergencyProtocol({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.steps,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final List<String> steps;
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
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: protocol.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(protocol.icon, color: protocol.accent, size: 22),
          ),
          title: Text(
            protocol.title,
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            protocol.subtitle,
            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          children: [
            for (int i = 0; i < protocol.steps.length; i++) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 22,
                      height: 22,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: protocol.accent.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: TextStyle(
                          color: protocol.accent,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        protocol.steps[i],
                        style: textTheme.bodyMedium?.copyWith(height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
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
