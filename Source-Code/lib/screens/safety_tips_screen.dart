import 'package:material_ui/material_ui.dart';

class SafetyTipsScreen extends StatefulWidget {
  const SafetyTipsScreen({super.key});

  @override
  State<SafetyTipsScreen> createState() => _SafetyTipsScreenState();
}

class _SafetyTipsScreenState extends State<SafetyTipsScreen> {
  String _selectedCategory = 'All';

  static const _categories = [
    'All',
    'PPE',
    'Fire',
    'Ergonomics',
    'Electrical',
    'Hazards',
  ];

  static const _tips = [
    _SafetyTip(
      category: 'PPE',
      icon: Icons.security_rounded,
      title: 'Inspect gear before every shift',
      body: 'Check helmets, gloves, goggles, and high-visibility vests for cracks, tears, or loose straps before starting work.',
    ),
    _SafetyTip(
      category: 'Fire',
      icon: Icons.local_fire_department_rounded,
      title: 'Keep exits clear at all times',
      body: 'Never store boxes, carts, or equipment in front of emergency doors, fire extinguishers, or pull stations.',
    ),
    _SafetyTip(
      category: 'Ergonomics',
      icon: Icons.accessibility_new_rounded,
      title: 'Lift with your legs, not your back',
      body: 'Keep heavy loads close to your body, avoid twisting while carrying, and ask for help or use a trolley for awkward items.',
    ),
    _SafetyTip(
      category: 'Electrical',
      icon: Icons.power_off_rounded,
      title: 'Unplug damaged cords immediately',
      body: 'Tag out frayed cables, cracked plugs, or overloaded power strips and report them before anyone uses them.',
    ),
    _SafetyTip(
      category: 'Hazards',
      icon: Icons.warning_amber_rounded,
      title: 'Report near-misses early',
      body: 'Small leaks, loose tiles, or dim lighting often cause bigger incidents. Flag them in CheckSafe so teams act quickly.',
    ),
    _SafetyTip(
      category: 'PPE',
      icon: Icons.hearing_rounded,
      title: 'Protect hearing in noisy zones',
      body: 'Wear rated earplugs or earmuffs whenever working around heavy machinery or sustained loud noise.',
    ),
    _SafetyTip(
      category: 'Ergonomics',
      icon: Icons.visibility_rounded,
      title: 'Take short micro-breaks',
      body: 'Follow the 20-20-20 rule at desks and stretch briefly every hour to reduce eye strain and repetitive stress.',
    ),
    _SafetyTip(
      category: 'Fire',
      icon: Icons.verified_rounded,
      title: 'Know your extinguisher type',
      body: 'Remember PASS: Pull the pin, Aim at the base, Squeeze the handle, Sweep side to side—only if the fire is small.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final visibleTips = _selectedCategory == 'All'
        ? _tips
        : _tips.where((tip) => tip.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Safety Tips')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD97706).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.lightbulb_rounded,
                        color: Color(0xFFD97706),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tip of the Day',
                            style: textTheme.labelMedium?.copyWith(
                              color: const Color(0xFFD97706),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'A 2-minute check before starting prevents most workplace slips and equipment incidents.',
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.38,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                return FilterChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _selectedCategory = category),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              itemCount: visibleTips.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final tip = visibleTips[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Icon(tip.icon, color: colors.primary, size: 21),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      tip.title,
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      tip.category,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                tip.body,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.42,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyTip {
  const _SafetyTip({
    required this.category,
    required this.icon,
    required this.title,
    required this.body,
  });

  final String category;
  final IconData icon;
  final String title;
  final String body;
}
