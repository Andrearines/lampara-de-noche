import 'dart:math' as math;
import 'package:flutter/material.dart';

class LavaBlob {
  final double xPercent;
  final double speed;
  final double baseRadius;
  final double phase;

  const LavaBlob({
    required this.xPercent,
    required this.speed,
    required this.baseRadius,
    required this.phase,
  });
}

class LavaPainter extends CustomPainter {
  final double animationValue; // 0.0 to 1.0
  final Color baseColor;
  final double intensity;

  static const List<LavaBlob> blobs = [
    LavaBlob(xPercent: 0.35, speed: 0.8, baseRadius: 65, phase: 0.0),
    LavaBlob(xPercent: 0.65, speed: 1.1, baseRadius: 80, phase: 1.8),
    LavaBlob(xPercent: 0.50, speed: 0.6, baseRadius: 95, phase: 3.5),
    LavaBlob(xPercent: 0.28, speed: 1.4, baseRadius: 50, phase: 4.8),
    LavaBlob(xPercent: 0.72, speed: 0.9, baseRadius: 60, phase: 2.2),
  ];

  LavaPainter({
    required this.animationValue,
    required this.baseColor,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Glass container capsule
    final minDim = math.min(size.width, size.height);
    final lampWidth = minDim * 0.55;
    final lampHeight = size.height * 0.75;
    final center = Offset(size.width / 2, size.height / 2);

    final lampRect = Rect.fromCenter(
      center: center,
      width: lampWidth,
      height: lampHeight,
    );
    final lampRRect = RRect.fromRectAndRadius(
      lampRect,
      Radius.circular(lampWidth / 2),
    );

    // Clip to lamp interior
    canvas.save();
    canvas.clipRRect(lampRRect);

    // Lamp background fluid
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          baseColor.withValues(alpha: 0.15 * intensity),
          baseColor.withValues(alpha: 0.35 * intensity),
          baseColor.withValues(alpha: 0.55 * intensity),
        ],
      ).createShader(lampRect);
    canvas.drawRect(lampRect, bgPaint);

    // Draw fluid blobs
    final blobPaint = Paint()..style = PaintingStyle.fill;

    for (final blob in blobs) {
      final t = (animationValue * blob.speed + blob.phase) % 1.0;
      // Ping-pong bounce: 0 -> 1 -> 0
      final yProgress = (math.sin(t * 2 * math.pi - math.pi / 2) + 1.0) / 2.0;

      final blobY = lampRect.bottom - (yProgress * (lampRect.height - blob.baseRadius * 1.5)) - blob.baseRadius * 0.8;
      final blobX = lampRect.left + (blob.xPercent * lampRect.width) + math.sin(animationValue * 4 * math.pi + blob.phase) * 12;

      // Stretch blob vertically as it moves
      final stretchY = 1.0 + (math.sin(t * 2 * math.pi).abs() * 0.25);
      final stretchX = 1.0 / stretchY;
      final radius = blob.baseRadius * (minDim / 600.0) * (0.8 + 0.4 * intensity);

      final blobRect = Rect.fromCenter(
        center: Offset(blobX, blobY),
        width: radius * 2 * stretchX,
        height: radius * 2 * stretchY,
      );

      blobPaint.shader = RadialGradient(
        center: const Alignment(-0.2, -0.3),
        colors: [
          Colors.white.withValues(alpha: 0.9 * intensity),
          baseColor.withValues(alpha: 0.85 * intensity),
          baseColor.withValues(alpha: 0.4 * intensity),
        ],
        stops: const [0.0, 0.6, 1.0],
      ).createShader(blobRect);

      canvas.drawOval(blobRect, blobPaint);
    }

    canvas.restore();

    // Draw glass shine highlight & frame
    final glassHighlightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.4),
          Colors.white.withValues(alpha: 0.05),
          Colors.white.withValues(alpha: 0.2),
        ],
      ).createShader(lampRect);

    canvas.drawRRect(lampRRect, glassHighlightPaint);

    // Base and Top metallic caps
    final capWidth = lampWidth * 0.85;
    final capHeight = 35.0;

    final capPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.grey.shade800,
          Colors.grey.shade600,
          Colors.grey.shade400,
          Colors.grey.shade700,
        ],
      ).createShader(Rect.fromLTWH(center.dx - capWidth / 2, lampRect.top - capHeight, capWidth, capHeight));

    // Top cap
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(center.dx, lampRect.top), width: capWidth, height: capHeight),
        const Radius.circular(8),
      ),
      capPaint,
    );

    // Bottom base
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(center.dx, lampRect.bottom), width: capWidth * 1.15, height: capHeight * 1.4),
        const Radius.circular(12),
      ),
      capPaint,
    );
  }

  @override
  bool shouldRepaint(covariant LavaPainter oldDelegate) => true;
}
