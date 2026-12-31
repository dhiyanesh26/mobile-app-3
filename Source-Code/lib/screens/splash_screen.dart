import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../widgets/checksafe_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onFinished,
    this.duration = const Duration(milliseconds: 2400),
  });

  final VoidCallback onFinished;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _textFade;
  late final Animation<double> _progress;

  Timer? _dismissTimer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

    _logoScale = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.38, curve: Curves.easeOutBack),
    );

    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.28),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.18, 0.52, curve: Curves.easeOutCubic),
      ),
    );

    _textFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.18, 0.50, curve: Curves.easeOut),
    );

    _progress = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.15, 0.96, curve: Curves.easeInOutCubic),
    );

    _introController.forward();
    _dismissTimer = Timer(widget.duration, _finish);
  }

  void _finish() {
    if (_completed || !mounted) return;
    _completed = true;
    _dismissTimer?.cancel();
    widget.onFinished();
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _pulseController.dispose();
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _finish,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            // Deep trustworthy safety gradient backdrop
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF0A3D3A),
                    Color(0xFF0F766E),
                    Color(0xFF0B4F4A),
                    Color(0xFF072B2E),
                  ],
                  stops: [0.0, 0.36, 0.72, 1.0],
                ),
              ),
            ),

            // Animated protective radar rings & subtle safety grid pattern
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _SafetyBackgroundPainter(
                    pulseProgress: _pulseController.value,
                  ),
                );
              },
            ),

            // Delicate decorative corner safety icons
            const _BackgroundSafetyIcons(),

            // Foreground branding content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
                child: Column(
                  children: [
                    const Spacer(flex: 3),

                    // Frosted protective ring + CheckSafe logo
                    FadeTransition(
                      opacity: _logoFade,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: Container(
                          width: 146,
                          height: 146,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.10),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.24),
                              width: 1.5,
                            ),
                          ),
                          child: Container(
                            width: 120,
                            height: 120,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.10),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.18),
                                width: 1,
                              ),
                            ),
                            child: const CheckSafeLogo(size: 88),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // App name & safety tagline
                    FadeTransition(
                      opacity: _textFade,
                      child: SlideTransition(
                        position: _textSlide,
                        child: Column(
                          children: [
                            const Text(
                              'CheckSafe',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.9,
                                height: 1.05,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Check smart. Stay protected.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.84),
                                fontSize: 15.5,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(flex: 3),

                    // Sleek status badge + progress bar + version footer
                    FadeTransition(
                      opacity: _textFade,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.20),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.lock_outline_rounded,
                                  color: Color(0xFF99F6E4),
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Offline-first • Local & Secure',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.90),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: 156,
                            child: AnimatedBuilder(
                              animation: _progress,
                              builder: (context, _) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: _progress.value,
                                    minHeight: 4,
                                    backgroundColor:
                                        Colors.white.withValues(alpha: 0.20),
                                    valueColor: const AlwaysStoppedAnimation<Color>(
                                      Color(0xFF5EEAD4),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Version 1.0.0',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.54),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackgroundSafetyIcons extends StatelessWidget {
  const _BackgroundSafetyIcons();

  @override
  Widget build(BuildContext context) {
    final tint = Colors.white.withValues(alpha: 0.06);
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: 84,
            left: -24,
            child: Transform.rotate(
              angle: -0.22,
              child: Icon(Icons.verified_user_outlined, size: 112, color: tint),
            ),
          ),
          Positioned(
            top: 150,
            right: 26,
            child: Transform.rotate(
              angle: 0.18,
              child: Icon(Icons.health_and_safety_outlined, size: 64, color: tint),
            ),
          ),
          Positioned(
            bottom: 185,
            left: 24,
            child: Transform.rotate(
              angle: -0.14,
              child: Icon(Icons.shield_outlined, size: 68, color: tint),
            ),
          ),
          Positioned(
            bottom: 88,
            right: -28,
            child: Transform.rotate(
              angle: 0.25,
              child: Icon(Icons.lock_outline_rounded, size: 120, color: tint),
            ),
          ),
        ],
      ),
    );
  }
}

class _SafetyBackgroundPainter extends CustomPainter {
  _SafetyBackgroundPainter({required this.pulseProgress});

  final double pulseProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.41);
    final shortest = size.shortestSide;

    // Soft teal radial spotlight behind the logo
    final glowRect = Rect.fromCircle(center: center, radius: shortest * 0.65);
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF5EEAD4).withValues(alpha: 0.22),
          const Color(0xFF14B8A6).withValues(alpha: 0.06),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(glowRect);
    canvas.drawCircle(center, shortest * 0.65, glowPaint);

    // Subtle geometric safety shield grid dots
    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..style = PaintingStyle.fill;
    const spacing = 36.0;
    for (double y = spacing * 0.5; y < size.height; y += spacing) {
      for (double x = spacing * 0.5; x < size.width; x += spacing) {
        final dist = (Offset(x, y) - center).distance;
        if (dist > shortest * 0.24 && dist < shortest * 0.92) {
          canvas.drawCircle(Offset(x, y), 1.4, dotPaint);
        }
      }
    }

    // Static concentric protective rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final factor in const [0.27, 0.40, 0.54, 0.69]) {
      ringPaint.color = Colors.white.withValues(alpha: 0.09 - (factor * 0.08));
      canvas.drawCircle(center, shortest * factor, ringPaint);
    }

    // Subtle expanding radar protection waves
    for (int i = 0; i < 2; i++) {
      final wave = (pulseProgress + i * 0.5) % 1.0;
      final radius = shortest * (0.20 + wave * 0.46);
      final opacity = (1.0 - wave) * 0.22;
      final pulsePaint = Paint()
        ..color = const Color(0xFF99F6E4).withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6;
      canvas.drawCircle(center, radius, pulsePaint);
    }

    // Faint arc accents framing the central protection zone
    final arcPaint = Paint()
      ..color = const Color(0xFF5EEAD4).withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.0;
    final arcRect = Rect.fromCircle(center: center, radius: shortest * 0.31);
    final sweepOffset = pulseProgress * math.pi * 2;
    canvas.drawArc(arcRect, sweepOffset, 0.55, false, arcPaint);
    canvas.drawArc(arcRect, sweepOffset + math.pi, 0.55, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _SafetyBackgroundPainter oldDelegate) {
    return oldDelegate.pulseProgress != pulseProgress;
  }
}
