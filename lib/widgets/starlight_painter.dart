import 'dart:math' as math;
import 'package:flutter/material.dart';

class Star {
  final double xRatio;
  final double yRatio;
  final double size;
  final double speed;
  final double phase;

  const Star({
    required this.xRatio,
    required this.yRatio,
    required this.size,
    required this.speed,
    required this.phase,
  });
}

class StarlightPainter extends CustomPainter {
  final double animationValue; // 0.0 to 1.0
  final Color baseColor;
  final double intensity;

  static final List<Star> _stars = List.generate(65, (i) {
    final rand = math.Random(i * 997 + 13);
    return Star(
      xRatio: rand.nextDouble(),
      yRatio: rand.nextDouble(),
      size: 1.2 + rand.nextDouble() * 2.8,
      speed: 0.5 + rand.nextDouble() * 1.5,
      phase: rand.nextDouble() * 2 * math.pi,
    );
  });

  StarlightPainter({
    required this.animationValue,
    required this.baseColor,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final starPaint = Paint()..style = PaintingStyle.fill;

    for (final star in _stars) {
      final t = animationValue * 2 * math.pi * star.speed + star.phase;
      final twinkle = (math.sin(t) + 1.0) / 2.0; // 0.0 to 1.0
      final alpha = (0.2 + 0.8 * twinkle) * intensity;

      final x = star.xRatio * size.width;
      final y = star.yRatio * size.height;

      starPaint.color = Colors.white.withValues(alpha: alpha.clamp(0.0, 1.0));
      canvas.drawCircle(Offset(x, y), star.size, starPaint);

      // Extra 4-point sparkle for larger stars
      if (star.size > 2.8 && twinkle > 0.6) {
        final sparkLength = star.size * 3.5 * twinkle;
        final sparkPaint = Paint()
          ..color = Colors.white.withValues(alpha: (alpha * 0.7).clamp(0.0, 1.0))
          ..strokeWidth = 1.0;
        canvas.drawLine(Offset(x - sparkLength, y), Offset(x + sparkLength, y), sparkPaint);
        canvas.drawLine(Offset(x, y - sparkLength), Offset(x, y + sparkLength), sparkPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant StarlightPainter oldDelegate) => true;
}
