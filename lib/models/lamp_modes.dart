import 'package:flutter/material.dart';

enum LightEffect {
  solid,
  candle,
  breathing,
  aurora,
  starlight,
  lava,
}

extension LightEffectExtension on LightEffect {
  String get displayName {
    switch (this) {
      case LightEffect.solid:
        return 'Luz Fija';
      case LightEffect.candle:
        return 'Vela Titilante';
      case LightEffect.breathing:
        return 'Respiración Zen';
      case LightEffect.aurora:
        return 'Ciclo Aurora';
      case LightEffect.starlight:
        return 'Cielo Estrellado';
      case LightEffect.lava:
        return 'Lámpara de Lava';
    }
  }

  IconData get icon {
    switch (this) {
      case LightEffect.solid:
        return Icons.wb_incandescent_rounded;
      case LightEffect.candle:
        return Icons.local_fire_department_rounded;
      case LightEffect.breathing:
        return Icons.air_rounded;
      case LightEffect.aurora:
        return Icons.all_inclusive_rounded;
      case LightEffect.starlight:
        return Icons.auto_awesome_rounded;
      case LightEffect.lava:
        return Icons.bubble_chart_rounded;
    }
  }

  String get description {
    switch (this) {
      case LightEffect.solid:
        return 'Iluminación continua y constante para la habitación.';
      case LightEffect.candle:
        return 'Parpadeo cálido y acogedor que simula la flama de una vela real.';
      case LightEffect.breathing:
        return 'Pulso suave y rítmico para sincronizar tu respiración antes de dormir.';
      case LightEffect.aurora:
        return 'Transición hipnótica y gradual a través de tonalidades relajantes.';
      case LightEffect.starlight:
        return 'Micro-destellos sutiles sobre un fondo nocturno pacífico.';
      case LightEffect.lava:
        return 'Esferas fluidas que flotan suavemente en movimiento continuo.';
    }
  }
}

enum LampStyle {
  ambientFull,
  modernOrb,
  cylinderMinimal,
}

extension LampStyleExtension on LampStyle {
  String get displayName {
    switch (this) {
      case LampStyle.ambientFull:
        return 'Pantalla Completa';
      case LampStyle.modernOrb:
        return 'Esfera Radiante';
      case LampStyle.cylinderMinimal:
        return 'Lámpara Nórdica';
    }
  }

  IconData get icon {
    switch (this) {
      case LampStyle.ambientFull:
        return Icons.crop_free_rounded;
      case LampStyle.modernOrb:
        return Icons.circle_outlined;
      case LampStyle.cylinderMinimal:
        return Icons.view_column_rounded;
    }
  }
}

enum ColorControlMode {
  temperature,
  custom,
}

class LampPreset {
  final String name;
  final String emoji;
  final Color? color;
  final double? kelvin;
  final LightEffect effect;

  const LampPreset({
    required this.name,
    required this.emoji,
    this.color,
    this.kelvin,
    this.effect = LightEffect.solid,
  });

  static const List<LampPreset> allPresets = [
    LampPreset(
      name: 'Vela Ámbar',
      emoji: '🕯️',
      kelvin: 1800,
      effect: LightEffect.candle,
    ),
    LampPreset(
      name: 'Atardecer Melatonina',
      emoji: '🌅',
      kelvin: 2200,
      effect: LightEffect.breathing,
    ),
    LampPreset(
      name: 'Cálido Dormitorio',
      emoji: '💡',
      kelvin: 2700,
      effect: LightEffect.solid,
    ),
    LampPreset(
      name: 'Luz de Luna',
      emoji: '🌙',
      kelvin: 4500,
      effect: LightEffect.starlight,
    ),
    LampPreset(
      name: 'Lavanda Relajante',
      emoji: '💜',
      color: Color(0xFF8A53B8),
      effect: LightEffect.breathing,
    ),
    LampPreset(
      name: 'Bosque Místico',
      emoji: '🌲',
      color: Color(0xFF1B5E20),
      effect: LightEffect.solid,
    ),
    LampPreset(
      name: 'Océano Profundo',
      emoji: '🌊',
      color: Color(0xFF0D47A1),
      effect: LightEffect.solid,
    ),
    LampPreset(
      name: 'Aurora Boreal',
      emoji: '🌌',
      color: Color(0xFF00BFA5),
      effect: LightEffect.aurora,
    ),
    LampPreset(
      name: 'Lava Retro',
      emoji: '🌋',
      color: Color(0xFFFF3D00),
      effect: LightEffect.lava,
    ),
    LampPreset(
      name: 'Rosa Dulce',
      emoji: '🌸',
      color: Color(0xFFD81B60),
      effect: LightEffect.solid,
    ),
  ];
}
