import 'package:material_ui/material_ui.dart';

import '../widgets/checksafe_logo.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onGetStarted,
  });

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 40,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Hero workplace safety visual card
                      _WorkplaceHeroCard(isDark: isDark),
                      const SizedBox(height: 28),

                      // Brand pill
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_user_rounded,
                                size: 15,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'CheckSafe',
                                style: textTheme.labelMedium?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Requested primary message
                      Text(
                        'Your Workplace Safety Partner',
                        style: textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.9,
                          height: 1.12,
                        ),
                      ),
                      const SizedBox(height: 12),

                      Text(
                        'Streamline daily inspections, spot hazards early, and keep verified safety records ready—right from your pocket.',
                        style: textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.48,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Key workplace safety highlights
                      const _FeatureHighlightRow(
                        icon: Icons.fact_check_rounded,
                        title: 'Structured Inspections',
                        subtitle: 'Run clear routines for teams, sites, and equipment.',
                      ),
                      const SizedBox(height: 12),
                      const _FeatureHighlightRow(
                        icon: Icons.flag_rounded,
                        title: 'Flag Hazards Fast',
                        subtitle: 'Highlight risks immediately for quick follow-up.',
                      ),
                      const SizedBox(height: 12),
                      const _FeatureHighlightRow(
                        icon: Icons.offline_pin_rounded,
                        title: 'Offline-Ready Logs',
                        subtitle: 'Save timestamped checks securely on your device.',
                      ),

                      const Spacer(),
                      const SizedBox(height: 28),

                      // Primary Get Started action
                      FilledButton(
                        onPressed: onGetStarted,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.1,
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Get Started'),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No account required • Works offline',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WorkplaceHeroCard extends StatelessWidget {
  const _WorkplaceHeroCard({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final gradientColors = isDark
        ? const [Color(0xFF0A3D3A), Color(0xFF0F766E), Color(0xFF155E75)]
        : const [Color(0xFF0D9488), Color(0xFF0F766E), Color(0xFF0B4F4A)];

    return Container(
      height: 230,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradientColors,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F766E).withValues(alpha: isDark ? 0.28 : 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Concentric subtle protection rings
          Positioned.fill(
            child: CustomPaint(painter: _HeroRingsPainter()),
          ),

          // Floating subtle workplace safety badges
          const Positioned(
            top: 24,
            left: 22,
            child: _FloatingBadge(
              icon: Icons.health_and_safety_rounded,
              label: 'Safety First',
            ),
          ),
          const Positioned(
            bottom: 24,
            right: 22,
            child: _FloatingBadge(
              icon: Icons.task_alt_rounded,
              label: 'Zero Gaps',
            ),
          ),

          // Subtle background icons
          Positioned(
            top: 18,
            right: 20,
            child: Icon(
              Icons.engineering_rounded,
              size: 56,
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          Positioned(
            bottom: 14,
            left: 22,
            child: Icon(
              Icons.security_rounded,
              size: 50,
              color: Colors.white.withValues(alpha: 0.11),
            ),
          ),

          // Center frosted CheckSafe emblem
          Container(
            width: 112,
            height: 112,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
                width: 1.5,
              ),
            ),
            child: const CheckSafeLogo(size: 76),
          ),
        ],
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  const _FloatingBadge({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.24)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF99F6E4)),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureHighlightRow extends StatelessWidget {
  const _FeatureHighlightRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: colors.primaryContainer.withValues(alpha: 0.72),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, size: 21, color: colors.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.38,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroRingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (final radius in const [74.0, 108.0, 146.0]) {
      paint.color = Colors.white.withValues(alpha: radius == 74 ? 0.16 : 0.08);
      canvas.drawCircle(center, radius, paint);
    }

    // Subtle soft glow behind center logo
    final glowRect = Rect.fromCircle(center: center, radius: 92);
    canvas.drawCircle(
      center,
      92,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF5EEAD4).withValues(alpha: 0.24),
            Colors.transparent,
          ],
        ).createShader(glowRect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
