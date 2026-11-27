import 'dart:math' as math;
import 'package:flutter/material.dart';

class CandlePainter extends CustomPainter {
  final double animationValue; // 0.0 to 1.0
  final Color baseColor;
  final double intensity;

  CandlePainter({
    required this.animationValue,
    required this.baseColor,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final minDim = math.min(size.width, size.height);

    // Multi-frequency flicker simulation
    final t = animationValue * 2 * math.pi;
    final flicker1 = math.sin(t * 3.7) * 0.08;
    final flicker2 = math.cos(t * 7.1) * 0.04;
    final flicker3 = math.sin(t * 13.3) * 0.02;
    final totalFlicker = (flicker1 + flicker2 + flicker3).clamp(-0.2, 0.2);

    final flameScale = 1.0 + totalFlicker * intensity;
    final swayX = math.sin(t * 2.1) * 8.0 * intensity;

    // Ambient radial glow from candle
    final glowRadius = (minDim * 0.65 * intensity * flameScale).clamp(40.0, minDim * 1.5);
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          baseColor.withValues(alpha: (0.85 * intensity).clamp(0.0, 1.0)),
          baseColor.withValues(alpha: (0.45 * intensity).clamp(0.0, 1.0)),
          baseColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: glowRadius));

    canvas.drawCircle(center, glowRadius, glowPaint);

    // Candle Wick & Candle Base
    final candleWidth = minDim * 0.22;
    final candleHeight = minDim * 0.35;
    final candleTop = center.dy + 40;
    final candleRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(center.dx, candleTop + candleHeight / 2),
        width: candleWidth,
        height: candleHeight,
      ),
      const Radius.circular(8),
    );

    // Candle body
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withValues(alpha: 0.20),
          Colors.white.withValues(alpha: 0.38),
          Colors.white.withValues(alpha: 0.15),
        ],
      ).createShader(candleRect.outerRect);
    canvas.drawRRect(candleRect, bodyPaint);

    // Candle Wick
    final wickPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.75)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx, candleTop),
      Offset(center.dx + swayX * 0.3, candleTop - 20),
      wickPaint,
    );

    // Flame Path
    final flameCenter = Offset(center.dx + swayX, candleTop - 22);
    final flameWidth = minDim * 0.12 * flameScale;
    final flameHeight = minDim * 0.24 * flameScale;

    // Outer flame (warm amber/orange)
    final outerFlamePath = Path();
    outerFlamePath.moveTo(flameCenter.dx, flameCenter.dy - flameHeight);
    outerFlamePath.cubicTo(
      flameCenter.dx + flameWidth * 1.3,
      flameCenter.dy - flameHeight * 0.3,
      flameCenter.dx + flameWidth,
      flameCenter.dy + 5,
      flameCenter.dx,
      flameCenter.dy + 5,
    );
    outerFlamePath.cubicTo(
      flameCenter.dx - flameWidth,
      flameCenter.dy + 5,
      flameCenter.dx - flameWidth * 1.3,
      flameCenter.dy - flameHeight * 0.3,
      flameCenter.dx,
      flameCenter.dy - flameHeight,
    );
    outerFlamePath.close();

    final outerFlamePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, 0.4),
        colors: [
          Colors.white,
          Colors.amberAccent,
          baseColor.withValues(alpha: 0.9),
          Colors.transparent,
        ],
        stops: const [0.0, 0.35, 0.75, 1.0],
      ).createShader(
        Rect.fromCenter(
          center: flameCenter,
          width: flameWidth * 2.4,
          height: flameHeight * 2,
        ),
      );
    canvas.drawPath(outerFlamePath, outerFlamePaint);

    // Inner bright core
    final innerFlamePath = Path();
    final innerScale = 0.5;
    innerFlamePath.moveTo(flameCenter.dx, flameCenter.dy - flameHeight * innerScale);
    innerFlamePath.cubicTo(
      flameCenter.dx + flameWidth * innerScale,
      flameCenter.dy - flameHeight * 0.2 * innerScale,
      flameCenter.dx + flameWidth * 0.7 * innerScale,
      flameCenter.dy + 2,
      flameCenter.dx,
      flameCenter.dy + 2,
    );
    innerFlamePath.cubicTo(
      flameCenter.dx - flameWidth * 0.7 * innerScale,
      flameCenter.dy + 2,
      flameCenter.dx - flameWidth * innerScale,
      flameCenter.dy - flameHeight * 0.2 * innerScale,
      flameCenter.dx,
      flameCenter.dy - flameHeight * innerScale,
    );
    innerFlamePath.close();

    final innerFlamePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.95)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    canvas.drawPath(innerFlamePath, innerFlamePaint);
  }

  @override
  bool shouldRepaint(covariant CandlePainter oldDelegate) => true;
}
