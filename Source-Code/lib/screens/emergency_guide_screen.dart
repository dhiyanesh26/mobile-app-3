import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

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
      subtitle: 'Immediate response when fire or smoke is detected',
      icon: Icons.local_fire_department_rounded,
      accent: Color(0xFFDC2626),
      steps: [
        'Activate the nearest fire alarm and loudly alert everyone nearby.',
        'Call local emergency services and report the exact floor or area.',
        'For a small, contained fire only, use a rated extinguisher with PASS (Pull, Aim, Squeeze, Sweep).',
        'Stay low under smoke, close doors behind you, and move to the nearest exit.',
      ],
      warning: 'Do NOT use elevators or re-enter the building until cleared by fire authorities.',
    ),
    _EmergencyProtocol(
      filterKey: 'Medical',
      title: 'Medical Emergency',
      subtitle: 'First response for injuries, fainting, or sudden illness',
      icon: Icons.medical_services_rounded,
      accent: Color(0xFF0284C7),
      steps: [
        'Check that the scene is safe before approaching the affected person.',
        'Call emergency services and clearly share your exact site address and room.',
        'Notify the trained workplace first-aider and retrieve the first-aid kit or AED if available.',
        'Keep the person calm, monitor breathing, and stay with them until help arrives.',
      ],
      warning: 'Do NOT move a seriously injured person unless there is immediate life-threatening danger.',
    ),
    _EmergencyProtocol(
      filterKey: 'Electrical',
      title: 'Electrical Emergency',
      subtitle: 'Response for electric shocks, sparks, or exposed live wires',
      icon: Icons.bolt_rounded,
      accent: Color(0xFFD97706),
      steps: [
        'Keep yourself and bystanders at a safe distance from any live source or wet area.',
        'Turn off the main circuit breaker or power source only if you can reach it safely.',
        'Cordon off the hazard zone and immediately alert facilities or maintenance.',
        'Call emergency medical services for any electric shock, burn, or loss of consciousness.',
      ],
      warning: 'Do NOT touch a person or metal object that may still be in contact with live power.',
    ),
    _EmergencyProtocol(
      filterKey: 'Evacuation',
      title: 'Evacuation',
      subtitle: 'Safe exit routes, assembly points, and headcount rules',
      icon: Icons.exit_to_app_rounded,
      accent: Color(0xFF0F766E),
      steps: [
        'Stop work immediately when an evacuation alarm or announcement sounds.',
        'Follow illuminated EXIT signs and use the closest safe stairwell to exit calmly.',
        'Assist visitors or colleagues who need mobility support along the way.',
        'Gather at the designated assembly point and check in with your safety warden for headcount.',
      ],
      warning: 'Do NOT stop to gather personal belongings or return inside before the official all-clear.',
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
                        'Prioritize personal safety first, call your local emergency number (112 / 911), and alert your site supervisor.',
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
                  const SizedBox(height: 8),
                  Text(
                    'Offline guide only — confirm your site-specific emergency desk number.',
                    style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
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
            'Response Protocols',
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final protocol in visibleGuides) ...[
            _ProtocolCard(
              protocol: protocol,
              initiallyExpanded: _selectedFilter != 'All',
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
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
  final List<String> steps;
  final String warning;
}

class _ProtocolCard extends StatelessWidget {
  const _ProtocolCard({
    required this.protocol,
    this.initiallyExpanded = false,
  });

  final _EmergencyProtocol protocol;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: ValueKey('${protocol.filterKey}-$initiallyExpanded'),
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: protocol.accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(protocol.icon, color: protocol.accent, size: 24),
          ),
          title: Text(
            protocol.title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            protocol.subtitle,
            style: textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
          children: [
            for (int i = 0; i < protocol.steps.length; i++) ...[
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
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
                        style: textTheme.bodyMedium?.copyWith(height: 1.42),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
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
