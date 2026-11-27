import 'package:flutter/material.dart';
import '../models/lamp_modes.dart';
import '../utils/color_temperature.dart';

class ColorWheelPicker extends StatelessWidget {
  final Color currentColor;
  final double currentKelvin;
  final ColorControlMode controlMode;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<double> onKelvinChanged;
  final ValueChanged<ColorControlMode> onModeChanged;
  final ValueChanged<LampPreset> onPresetSelected;

  const ColorWheelPicker({
    super.key,
    required this.currentColor,
    required this.currentKelvin,
    required this.controlMode,
    required this.onColorChanged,
    required this.onKelvinChanged,
    required this.onModeChanged,
    required this.onPresetSelected,
  });

  static const List<Color> quickPalette = [
    Color(0xFFFFB74D), // Soft Amber
    Color(0xFFFF7043), // Deep Sunset
    Color(0xFFE57373), // Coral Rose
    Color(0xFFBA68C8), // Soft Violet
    Color(0xFF7986CB), // Indigo Night
    Color(0xFF4FC3F7), // Moonlight Cyan
    Color(0xFF81C784), // Zen Mint
    Color(0xFFFFF176), // Gentle Warm Yellow
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mode Selector: Temperatura (Kelvin) vs Color Libre
        Row(
          children: [
            Expanded(
              child: _buildModeTab(
                title: 'Temperatura (Kelvin)',
                icon: Icons.thermostat_rounded,
                isSelected: controlMode == ColorControlMode.temperature,
                onTap: () => onModeChanged(ColorControlMode.temperature),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildModeTab(
                title: 'Color Personalizado',
                icon: Icons.palette_rounded,
                isSelected: controlMode == ColorControlMode.custom,
                onTap: () => onModeChanged(ColorControlMode.custom),
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),

        if (controlMode == ColorControlMode.temperature)
          _buildTemperatureControls()
        else
          _buildCustomColorControls(),

        const SizedBox(height: 20),

        // Quick Presets
        const Text(
          'Ambientes & Escenas',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.white70,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 78,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: LampPreset.allPresets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final preset = LampPreset.allPresets[index];
              return _buildPresetItem(preset);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildModeTab({
    required String title,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.white.withValues(alpha: 0.18)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.35)
                : Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : Colors.white60,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  color: isSelected ? Colors.white : Colors.white60,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemperatureControls() {
    final tempColor = ColorTemperature.kelvinToColor(currentKelvin);
    final desc = ColorTemperature.getTemperatureDescription(currentKelvin);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${currentKelvin.round()} K',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: tempColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white30, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: tempColor.withValues(alpha: 0.5),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Kelvin Gradient Slider Track
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 12,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFF5000), // 1000K
                    Color(0xFFFF8B19), // 1800K
                    Color(0xFFFFB46B), // 2700K
                    Color(0xFFFFE3CD), // 4000K
                    Color(0xFFE0EEFF), // 5500K
                    Color(0xFFBAD8FF), // 7500K
                  ],
                ),
              ),
            ),
            SliderTheme(
              data: SliderThemeData(
                trackHeight: 12,
                activeTrackColor: Colors.transparent,
                inactiveTrackColor: Colors.transparent,
                thumbColor: Colors.white,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                overlayColor: Colors.white.withValues(alpha: 0.2),
              ),
              child: Slider(
                value: currentKelvin,
                min: 1000.0,
                max: 7500.0,
                onChanged: onKelvinChanged,
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('1000K (Cálido)', style: TextStyle(fontSize: 10, color: Colors.white54)),
              Text('4000K (Neutro)', style: TextStyle(fontSize: 10, color: Colors.white54)),
              Text('7500K (Frío)', style: TextStyle(fontSize: 10, color: Colors.white54)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCustomColorControls() {
    final hsl = HSLColor.fromColor(currentColor);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Quick Swatches
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: quickPalette.map((color) {
            final isSelected = currentColor.toARGB32() == color.toARGB32();
            return GestureDetector(
              onTap: () => onColorChanged(color),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.transparent,
                    width: 2.5,
                  ),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: color.withValues(alpha: 0.6),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        // Continuous Hue Slider
        const Text(
          'Tono de Color (Matiz)',
          style: TextStyle(fontSize: 11, color: Colors.white70),
        ),
        const SizedBox(height: 6),
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              height: 12,
              margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: const LinearGradient(
                  colors: [
                    Colors.red,
                    Colors.yellow,
                    Colors.green,
                    Colors.cyan,
                    Colors.blue,
                    Colors.purple,
                    Colors.red,
                  ],
                ),
              ),
            ),
            SliderTheme(
              data: SliderThemeData(
                trackHeight: 12,
                activeTrackColor: Colors.transparent,
                inactiveTrackColor: Colors.transparent,
                thumbColor: Colors.white,
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                overlayColor: Colors.white.withValues(alpha: 0.2),
              ),
              child: Slider(
                value: hsl.hue,
                min: 0.0,
                max: 360.0,
                onChanged: (newHue) {
                  onColorChanged(
                    HSLColor.fromAHSL(
                      1.0,
                      newHue,
                      hsl.saturation.clamp(0.4, 1.0),
                      hsl.lightness.clamp(0.3, 0.7),
                    ).toColor(),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // Saturation Slider
        const Text(
          'Saturación / Pureza',
          style: TextStyle(fontSize: 11, color: Colors.white70),
        ),
        const SizedBox(height: 6),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 6,
            activeTrackColor: currentColor,
            inactiveTrackColor: Colors.white12,
            thumbColor: Colors.white,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
          ),
          child: Slider(
            value: hsl.saturation,
            min: 0.1,
            max: 1.0,
            onChanged: (newSat) {
              onColorChanged(
                hsl.withSaturation(newSat).toColor(),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPresetItem(LampPreset preset) {
    return GestureDetector(
      onTap: () => onPresetSelected(preset),
      child: Container(
        width: 105,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              preset.emoji,
              style: const TextStyle(fontSize: 22),
            ),
            const SizedBox(height: 4),
            Text(
              preset.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
