import 'package:material_ui/material_ui.dart';

/// Vector CheckSafe emblem combining a modern shield silhouette with a crisp checkmark.
class CheckSafeLogo extends StatelessWidget {
  const CheckSafeLogo({
    super.key,
    this.size = 96,
    this.showGlow = true,
  });

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: showGlow
            ? BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2DD4BF).withValues(alpha: 0.32),
                    blurRadius: size * 0.42,
                    spreadRadius: size * 0.04,
                  ),
                ],
              )
            : const BoxDecoration(),
        child: CustomPaint(
          size: Size.square(size),
          painter: _CheckSafeShieldPainter(),
        ),
      ),
    );
  }
}

class _CheckSafeShieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final shieldPath = _buildShieldPath(w, h);

    // Outer shield gradient fill
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFFFFF),
          Color(0xFFE6FFFA),
          Color(0xFFCCFBF1),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawShadow(shieldPath, const Color(0xFF042F2E), w * 0.12, true);
    canvas.drawPath(shieldPath, fillPaint);

    // Subtle crisp inner shield accent
    final innerPath = _buildShieldPath(w * 0.84, h * 0.84)
        .shift(Offset(w * 0.08, h * 0.08));
    final innerPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0D9488),
          Color(0xFF0F766E),
          Color(0xFF115E59),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(innerPath, innerPaint);

    // Subtle top glossy highlight inside shield
    canvas.save();
    canvas.clipPath(innerPath);
    final highlightPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.42)
      ..quadraticBezierTo(w * 0.5, h * 0.58, 0, h * 0.34)
      ..close();
    canvas.drawPath(
      highlightPath,
      Paint()..color = Colors.white.withValues(alpha: 0.12),
    );
    canvas.restore();

    // Bold rounded checkmark
    final checkPath = Path()
      ..moveTo(w * 0.31, h * 0.50)
      ..lineTo(w * 0.44, h * 0.63)
      ..lineTo(w * 0.70, h * 0.36);

    final checkPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.105
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(checkPath, checkPaint);
  }

  Path _buildShieldPath(double w, double h) {
    return Path()
      ..moveTo(w * 0.50, h * 0.04)
      ..cubicTo(w * 0.66, h * 0.11, w * 0.80, h * 0.14, w * 0.90, h * 0.16)
      ..quadraticBezierTo(w * 0.93, h * 0.165, w * 0.93, h * 0.21)
      ..lineTo(w * 0.93, h * 0.47)
      ..cubicTo(w * 0.93, h * 0.72, w * 0.74, h * 0.88, w * 0.52, h * 0.96)
      ..quadraticBezierTo(w * 0.50, h * 0.968, w * 0.48, h * 0.96)
      ..cubicTo(w * 0.26, h * 0.88, w * 0.07, h * 0.72, w * 0.07, h * 0.47)
      ..lineTo(w * 0.07, h * 0.21)
      ..quadraticBezierTo(w * 0.07, h * 0.165, w * 0.10, h * 0.16)
      ..cubicTo(w * 0.20, h * 0.14, w * 0.34, h * 0.11, w * 0.50, h * 0.04)
      ..close();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
