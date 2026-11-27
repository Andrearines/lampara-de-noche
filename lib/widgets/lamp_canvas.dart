import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/lamp_modes.dart';
import 'candle_painter.dart';
import 'lava_painter.dart';
import 'starlight_painter.dart';

class LampCanvas extends StatelessWidget {
  final Color baseColor;
  final double brightness; // 0.05 to 1.0
  final double intensity; // 0.1 to 1.0 (diffusion radius)
  final LightEffect effect;
  final LampStyle style;
  final double animationProgress; // 0.0 to 1.0

  const LampCanvas({
    super.key,
    required this.baseColor,
    required this.brightness,
    required this.intensity,
    required this.effect,
    required this.style,
    required this.animationProgress,
  });

  @override
  Widget build(BuildContext context) {
    // Dynamic color calculation (handling breathing or aurora effects)
    Color activeColor = baseColor;
    double activeBrightness = brightness;

    if (effect == LightEffect.breathing) {
      // 4-7-8 relaxed breathing rhythm wave
      final wave = (math.sin(animationProgress * 2 * math.pi) + 1.0) / 2.0; // 0.0 to 1.0
      // Breathe between 25% and 100% of current brightness
      activeBrightness = (brightness * (0.28 + 0.72 * wave)).clamp(0.02, 1.0);
    } else if (effect == LightEffect.aurora) {
      // Cycle through smooth HSL hues
      final hsl = HSLColor.fromColor(baseColor);
      final cycledHue = (hsl.hue + animationProgress * 360.0) % 360.0;
      activeColor = hsl.withHue(cycledHue).toColor();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);

        return Stack(
          children: [
            // Ambient Room Illumination (Base Layer)
            Positioned.fill(
              child: _buildAmbientBackdrop(size, activeColor, activeBrightness),
            ),

            // Starlight overlay if active
            if (effect == LightEffect.starlight)
              Positioned.fill(
                child: CustomPaint(
                  painter: StarlightPainter(
                    animationValue: animationProgress,
                    baseColor: activeColor,
                    intensity: activeBrightness,
                  ),
                ),
              ),

            // Candle effect if active
            if (effect == LightEffect.candle)
              Positioned.fill(
                child: CustomPaint(
                  painter: CandlePainter(
                    animationValue: animationProgress,
                    baseColor: activeColor,
                    intensity: activeBrightness,
                  ),
                ),
              )
            // Lava effect if active
            else if (effect == LightEffect.lava)
              Positioned.fill(
                child: CustomPaint(
                  painter: LavaPainter(
                    animationValue: animationProgress,
                    baseColor: activeColor,
                    intensity: activeBrightness,
                  ),
                ),
              )
            // Physical Lamp 3D Geometry (Orb or Cylinder) if not fullscreen
            else if (style != LampStyle.ambientFull)
              Positioned.fill(
                child: _buildPhysicalLamp(size, activeColor, activeBrightness),
              ),

            // Overall brightness dimmer mask (Ensures ultra-dark bedroom capability)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  color: Colors.black.withValues(
                    alpha: (1.0 - activeBrightness).clamp(0.0, 0.96),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAmbientBackdrop(Size size, Color color, double bright) {
    final center = Offset(size.width / 2, size.height * 0.48);
    final maxDim = math.max(size.width, size.height);
    final glowRadius = maxDim * (0.35 + 0.65 * intensity);

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF030305), // Deep midnight black background
        gradient: RadialGradient(
          center: Alignment(
            (center.dx / size.width) * 2 - 1,
            (center.dy / size.height) * 2 - 1,
          ),
          radius: (glowRadius / maxDim) * 1.4,
          colors: [
            color.withValues(alpha: (0.95 * bright).clamp(0.0, 1.0)),
            color.withValues(alpha: (0.60 * bright).clamp(0.0, 1.0)),
            color.withValues(alpha: (0.25 * bright).clamp(0.0, 1.0)),
            Colors.black,
          ],
          stops: const [0.0, 0.35, 0.70, 1.0],
        ),
      ),
    );
  }

  Widget _buildPhysicalLamp(Size size, Color color, double bright) {
    final minDim = math.min(size.width, size.height);

    if (style == LampStyle.modernOrb) {
      // Modern 3D glowing sphere
      final orbRadius = minDim * 0.26;

      return Center(
        child: SizedBox(
          width: orbRadius * 2.8,
          height: orbRadius * 2.8,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer atmospheric halo
              Container(
                width: orbRadius * 2.6,
                height: orbRadius * 2.6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: (0.8 * bright).clamp(0.0, 1.0)),
                      blurRadius: 80 * intensity,
                      spreadRadius: 25 * intensity,
                    ),
                  ],
                ),
              ),
              // Glass Sphere with internal light diffusion
              Container(
                width: orbRadius * 2,
                height: orbRadius * 2,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.25, -0.3),
                    radius: 0.85,
                    colors: [
                      Colors.white,
                      color,
                      color.withValues(alpha: 0.85),
                      color.withValues(alpha: 0.5),
                    ],
                    stops: const [0.0, 0.4, 0.8, 1.0],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.4),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              // Minimalist Base Stand
              Positioned(
                bottom: 8,
                child: Container(
                  width: orbRadius * 0.9,
                  height: 14,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(7),
                    gradient: LinearGradient(
                      colors: [
                        Colors.grey.shade900,
                        Colors.grey.shade700,
                        Colors.grey.shade900,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.7),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      // Scandinavian Minimal Cylinder Lamp
      final lampWidth = minDim * 0.38;
      final lampHeight = minDim * 0.58;

      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Frosted Shade Cylinder
            Container(
              width: lampWidth,
              height: lampHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(lampWidth * 0.12),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    color.withValues(alpha: 0.75),
                    Colors.white.withValues(alpha: 0.95),
                    color.withValues(alpha: 0.8),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: (0.75 * bright).clamp(0.0, 1.0)),
                    blurRadius: 65 * intensity,
                    spreadRadius: 15 * intensity,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Natural Wooden/Brushed Base
            Container(
              width: lampWidth * 0.75,
              height: 22,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF3E2723),
                    Color(0xFF5D4037),
                    Color(0xFF2E1C16),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.8),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }
}
