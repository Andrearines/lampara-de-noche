import 'dart:math' as math;
import 'package:flutter/material.dart';

class ColorTemperature {
  /// Converts Kelvin color temperature (1000K - 10000K) to an accurate RGB color
  /// based on Tanner Helland's algorithm (Planckian Locus approximation).
  static Color kelvinToColor(double kelvin) {
    final clampedKelvin = kelvin.clamp(1000.0, 10000.0);
    final temp = clampedKelvin / 100.0;

    double red;
    double green;
    double blue;

    // Calculate Red
    if (temp <= 66) {
      red = 255.0;
    } else {
      final r = temp - 60.0;
      red = 329.698727446 * math.pow(r, -0.1332047592);
      red = red.clamp(0.0, 255.0);
    }

    // Calculate Green
    if (temp <= 66) {
      green = 99.4708025861 * math.log(temp) - 161.1195681661;
      green = green.clamp(0.0, 255.0);
    } else {
      final g = temp - 60.0;
      green = 288.1221695283 * math.pow(g, -0.0755148492);
      green = green.clamp(0.0, 255.0);
    }

    // Calculate Blue
    if (temp >= 66) {
      blue = 255.0;
    } else if (temp <= 19) {
      blue = 0.0;
    } else {
      final b = temp - 10.0;
      blue = 138.5177312231 * math.log(b) - 305.0447927307;
      blue = blue.clamp(0.0, 255.0);
    }

    return Color.fromARGB(
      255,
      red.round().clamp(0, 255),
      green.round().clamp(0, 255),
      blue.round().clamp(0, 255),
    );
  }

  /// Returns a descriptive name in Spanish for the given Kelvin temperature
  static String getTemperatureDescription(double kelvin) {
    if (kelvin < 1500) {
      return 'Fuego Íntimo (Ultra Cálido)';
    } else if (kelvin < 2200) {
      return 'Luz de Vela (Melatonina)';
    } else if (kelvin < 2800) {
      return 'Incandescente Cálido';
    } else if (kelvin < 3600) {
      return 'Blanco Cálido Suave';
    } else if (kelvin < 4500) {
      return 'Blanco Neutro Relajante';
    } else if (kelvin < 5800) {
      return 'Luz de Luna / Natural';
    } else {
      return 'Luz Fría / Amanecer';
    }
  }
}
