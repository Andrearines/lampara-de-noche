import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/lamp_modes.dart';
import 'color_wheel_picker.dart';

class LampControlsSheet extends StatefulWidget {
  final double brightness;
  final double intensity;
  final Color baseColor;
  final double kelvin;
  final ColorControlMode colorControlMode;
  final LightEffect activeEffect;
  final LampStyle activeStyle;
  final bool isWakelockEnabled;
  final bool isClockVisible;
  final int? sleepTimerMinutes;
  final Duration? remainingSleepTime;
  final bool isLampOn;

  final ValueChanged<double> onBrightnessChanged;
  final ValueChanged<double> onIntensityChanged;
  final ValueChanged<Color> onColorChanged;
  final ValueChanged<double> onKelvinChanged;
  final ValueChanged<ColorControlMode> onColorControlModeChanged;
  final ValueChanged<LampPreset> onPresetSelected;
  final ValueChanged<LightEffect> onEffectChanged;
  final ValueChanged<LampStyle> onStyleChanged;
  final ValueChanged<bool> onWakelockToggle;
  final ValueChanged<bool> onClockToggle;
  final ValueChanged<int?> onSleepTimerSet;
  final VoidCallback onToggleLampPower;
  final VoidCallback onClose;

  const LampControlsSheet({
    super.key,
    required this.brightness,
    required this.intensity,
    required this.baseColor,
    required this.kelvin,
    required this.colorControlMode,
    required this.activeEffect,
    required this.activeStyle,
    required this.isWakelockEnabled,
    required this.isClockVisible,
    required this.sleepTimerMinutes,
    required this.remainingSleepTime,
    required this.isLampOn,
    required this.onBrightnessChanged,
    required this.onIntensityChanged,
    required this.onColorChanged,
    required this.onKelvinChanged,
    required this.onColorControlModeChanged,
    required this.onPresetSelected,
    required this.onEffectChanged,
    required this.onStyleChanged,
    required this.onWakelockToggle,
    required this.onClockToggle,
    required this.onSleepTimerSet,
    required this.onToggleLampPower,
    required this.onClose,
  });

  @override
  State<LampControlsSheet> createState() => _LampControlsSheetState();
}

class _LampControlsSheetState extends State<LampControlsSheet>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Material(
          color: const Color(0xFF121318).withValues(alpha: 0.88),
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            side: BorderSide(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1,
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Top Header with Power & Quick Status
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: widget.onToggleLampPower,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: widget.isLampOn
                                    ? Colors.amber.withValues(alpha: 0.25)
                                    : Colors.white10,
                                border: Border.all(
                                  color: widget.isLampOn
                                      ? Colors.amber
                                      : Colors.white24,
                                ),
                              ),
                              child: Icon(
                                Icons.power_settings_new_rounded,
                                size: 20,
                                color: widget.isLampOn
                                    ? Colors.amberAccent
                                    : Colors.white54,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.isLampOn ? 'Lámpara Encendida' : 'Lámpara Apagada',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '${(widget.brightness * 100).round()}% Brillo • ${widget.activeEffect.displayName}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.white60,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70),
                        onPressed: widget.onClose,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // Navigation Tabs
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    indicator: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white60,
                    labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    tabs: const [
                      Tab(icon: Icon(Icons.tune_rounded, size: 18), text: 'Luz'),
                      Tab(icon: Icon(Icons.palette_rounded, size: 18), text: 'Color'),
                      Tab(icon: Icon(Icons.auto_awesome_rounded, size: 18), text: 'Efectos'),
                      Tab(icon: Icon(Icons.timer_outlined, size: 18), text: 'Tiempo'),
                    ],
                  ),
                ),

                // Tab Views Content
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 330),
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildLightTab(),
                      _buildColorTab(),
                      _buildEffectsTab(),
                      _buildTimerTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // TAB 1: Luz y Brillo
  Widget _buildLightTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Brightness Control
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.brightness_medium_rounded, size: 18, color: Colors.amberAccent),
                  SizedBox(width: 8),
                  Text('Brillo de Pantalla', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                ],
              ),
              Text(
                '${(widget.brightness * 100).round()}%',
                style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: Colors.amberAccent,
              inactiveTrackColor: Colors.white12,
              thumbColor: Colors.white,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: widget.brightness,
              min: 0.04,
              max: 1.0,
              onChanged: widget.onBrightnessChanged,
            ),
          ),

          const SizedBox(height: 12),

          // Intensity / Spread Control
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.blur_on_rounded, size: 18, color: Colors.lightBlueAccent),
                  SizedBox(width: 8),
                  Text('Intensidad de Difusión', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
                ],
              ),
              Text(
                '${(widget.intensity * 100).round()}%',
                style: const TextStyle(color: Colors.lightBlueAccent, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: Colors.lightBlueAccent,
              inactiveTrackColor: Colors.white12,
              thumbColor: Colors.white,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: widget.intensity,
              min: 0.1,
              max: 1.0,
              onChanged: widget.onIntensityChanged,
            ),
          ),

          const SizedBox(height: 14),

          // Style Selector
          const Text('Diseño Visual de la Lámpara', style: TextStyle(fontSize: 12, color: Colors.white70)),
          const SizedBox(height: 8),
          Row(
            children: LampStyle.values.map((style) {
              final isSel = widget.activeStyle == style;
              return Expanded(
                child: GestureDetector(
                  onTap: () => widget.onStyleChanged(style),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isSel ? Colors.white.withValues(alpha: 0.18) : Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSel ? Colors.white.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(style.icon, size: 20, color: isSel ? Colors.white : Colors.white60),
                        const SizedBox(height: 4),
                        Text(
                          style.displayName,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                            color: isSel ? Colors.white : Colors.white60,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 14),

          // Extra Toggles (Wakelock & Reloj)
          Row(
            children: [
              Expanded(
                child: SwitchListTile.adaptive(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Mantener Pantalla', style: TextStyle(fontSize: 12, color: Colors.white)),
                  subtitle: const Text('Evita bloqueo', style: TextStyle(fontSize: 10, color: Colors.white54)),
                  value: widget.isWakelockEnabled,
                  onChanged: widget.onWakelockToggle,
                ),
              ),
              Expanded(
                child: SwitchListTile.adaptive(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Reloj Digital', style: TextStyle(fontSize: 12, color: Colors.white)),
                  subtitle: const Text('Hora visible', style: TextStyle(fontSize: 10, color: Colors.white54)),
                  value: widget.isClockVisible,
                  onChanged: widget.onClockToggle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // TAB 2: Color y Temperatura
  Widget _buildColorTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: ColorWheelPicker(
        currentColor: widget.baseColor,
        currentKelvin: widget.kelvin,
        controlMode: widget.colorControlMode,
        onColorChanged: widget.onColorChanged,
        onKelvinChanged: widget.onKelvinChanged,
        onModeChanged: widget.onColorControlModeChanged,
        onPresetSelected: widget.onPresetSelected,
      ),
    );
  }

  // TAB 3: Efectos Dinámicos
  Widget _buildEffectsTab() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      itemCount: LightEffect.values.length,
      itemBuilder: (context, index) {
        final effect = LightEffect.values[index];
        final isSelected = widget.activeEffect == effect;

        return GestureDetector(
          onTap: () => widget.onEffectChanged(effect),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? Colors.white.withValues(alpha: 0.16) : Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isSelected ? Colors.amberAccent.withValues(alpha: 0.6) : Colors.white.withValues(alpha: 0.06),
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.amber.withValues(alpha: 0.25) : Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    effect.icon,
                    size: 22,
                    color: isSelected ? Colors.amberAccent : Colors.white70,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        effect.displayName,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        effect.description,
                        style: const TextStyle(fontSize: 11, color: Colors.white60),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check_circle_rounded, color: Colors.amberAccent, size: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  // TAB 4: Temporizador de Apagado (Sleep Timer)
  Widget _buildTimerTab() {
    final timerOptions = [null, 15, 30, 45, 60, 90, 120];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Temporizador de Apagado',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              if (widget.remainingSleepTime != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.amber.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    'Apagando en ${_formatDuration(widget.remainingSleepTime!)}',
                    style: const TextStyle(
                      color: Colors.amberAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'La lámpara se atenuará progresivamente hasta apagarse para asegurar un sueño profundo.',
            style: TextStyle(fontSize: 12, color: Colors.white60),
          ),
          const SizedBox(height: 16),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: timerOptions.map((minutes) {
              final isSelected = widget.sleepTimerMinutes == minutes;
              final label = minutes == null ? 'Desactivado' : '$minutes min';

              return ChoiceChip(
                label: Text(label),
                selected: isSelected,
                onSelected: (_) => widget.onSleepTimerSet(minutes),
                selectedColor: Colors.amberAccent.withValues(alpha: 0.25),
                backgroundColor: Colors.white.withValues(alpha: 0.06),
                side: BorderSide(
                  color: isSelected ? Colors.amberAccent : Colors.white12,
                ),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.amberAccent : Colors.white70,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    return '${minutes}m ${seconds.toString().padLeft(2, '0')}s';
  }
}
