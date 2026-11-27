import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'models/lamp_modes.dart';
import 'utils/color_temperature.dart';
import 'widgets/digital_clock.dart';
import 'widgets/lamp_canvas.dart';
import 'widgets/lamp_controls_sheet.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Enable immersive full screen on mobile devices
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const NightLampApp());
}

class NightLampApp extends StatelessWidget {
  const NightLampApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lámpara de Noche',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF9800),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const NightLampScreen(),
    );
  }
}

class NightLampScreen extends StatefulWidget {
  const NightLampScreen({super.key});

  @override
  State<NightLampScreen> createState() => _NightLampScreenState();
}

class _NightLampScreenState extends State<NightLampScreen>
    with SingleTickerProviderStateMixin {
  // Lamp State
  bool _isLampOn = true;
  double _brightness = 0.70;
  double _intensity = 0.65;
  double _kelvin = 2200.0; // Warm amber candle default
  Color _baseColor = ColorTemperature.kelvinToColor(2200.0);
  ColorControlMode _colorControlMode = ColorControlMode.temperature;
  LightEffect _activeEffect = LightEffect.candle;
  LampStyle _activeStyle = LampStyle.ambientFull;

  // UI & System State
  bool _showControls = true;
  bool _isLocked = false;
  bool _isClockVisible = true;
  bool _isWakelockEnabled = true;

  // Sleep Timer
  int? _sleepTimerMinutes;
  Timer? _sleepTimer;
  Duration? _remainingSleepTime;
  double _originalBrightnessBeforeFade = 0.70;

  // Animation controller for continuous effects
  late AnimationController _animController;

  // Gesture feedback indicator
  String? _gestureFeedbackText;
  Timer? _gestureFeedbackTimer;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _updateWakelock();
  }

  @override
  void dispose() {
    _animController.dispose();
    _sleepTimer?.cancel();
    _gestureFeedbackTimer?.cancel();
    super.dispose();
  }

  void _updateWakelock() {
    try {
      if (_isWakelockEnabled && _isLampOn) {
        WakelockPlus.enable();
      } else {
        WakelockPlus.disable();
      }
    } catch (_) {
      // Ignored if platform doesn't support wakelock
    }
  }

  void _showGestureFeedback(String text) {
    setState(() {
      _gestureFeedbackText = text;
    });
    _gestureFeedbackTimer?.cancel();
    _gestureFeedbackTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        setState(() {
          _gestureFeedbackText = null;
        });
      }
    });
  }

  // Sleep Timer logic
  void _setSleepTimer(int? minutes) {
    _sleepTimer?.cancel();
    setState(() {
      _sleepTimerMinutes = minutes;
      if (minutes != null) {
        _remainingSleepTime = Duration(minutes: minutes);
        _originalBrightnessBeforeFade = _brightness;
        _startSleepTimerCountdown();
        _showGestureFeedback('Temporizador: $minutes min');
      } else {
        _remainingSleepTime = null;
        _showGestureFeedback('Temporizador desactivado');
      }
    });
  }

  void _startSleepTimerCountdown() {
    _sleepTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSleepTime == null || _remainingSleepTime!.inSeconds <= 0) {
        timer.cancel();
        _onSleepTimerFinished();
        return;
      }

      setState(() {
        _remainingSleepTime = _remainingSleepTime! - const Duration(seconds: 1);

        // Progressive fade out in the last 3 minutes
        if (_remainingSleepTime!.inMinutes < 3) {
          final totalSec = 180.0;
          final currentSec = _remainingSleepTime!.inSeconds.toDouble().clamp(0.0, totalSec);
          final fadeFactor = (currentSec / totalSec).clamp(0.04, 1.0);
          _brightness = (_originalBrightnessBeforeFade * fadeFactor).clamp(0.04, 1.0);
        }
      });
    });
  }

  void _onSleepTimerFinished() {
    setState(() {
      _isLampOn = false;
      _sleepTimerMinutes = null;
      _remainingSleepTime = null;
    });
    _updateWakelock();
    _showGestureFeedback('Lámpara apagada por temporizador');
  }

  void _toggleLampPower() {
    setState(() {
      _isLampOn = !_isLampOn;
    });
    _updateWakelock();
    _showGestureFeedback(_isLampOn ? 'Lámpara Encendida' : 'Lámpara Apagada');
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    if (_isLocked || !_isLampOn) return;
    // Drag up to increase brightness, drag down to decrease
    final delta = -details.primaryDelta! / 300.0;
    setState(() {
      _brightness = (_brightness + delta).clamp(0.04, 1.0);
    });
    _showGestureFeedback('Brillo: ${(_brightness * 100).round()}%');
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    if (_isLocked || !_isLampOn) return;
    final delta = details.primaryDelta! / 300.0;

    if (_colorControlMode == ColorControlMode.temperature) {
      setState(() {
        _kelvin = (_kelvin + delta * 2000).clamp(1000.0, 7500.0);
        _baseColor = ColorTemperature.kelvinToColor(_kelvin);
      });
      _showGestureFeedback('Temp: ${_kelvin.round()} K');
    } else {
      final hsl = HSLColor.fromColor(_baseColor);
      final newHue = (hsl.hue + delta * 180) % 360;
      setState(() {
        _baseColor = hsl.withHue(newHue < 0 ? newHue + 360 : newHue).toColor();
      });
      _showGestureFeedback('Tono Ajustado');
    }
  }

  void _handlePresetSelected(LampPreset preset) {
    setState(() {
      if (preset.kelvin != null) {
        _kelvin = preset.kelvin!;
        _baseColor = ColorTemperature.kelvinToColor(_kelvin);
        _colorControlMode = ColorControlMode.temperature;
      } else if (preset.color != null) {
        _baseColor = preset.color!;
        _colorControlMode = ColorControlMode.custom;
      }
      _activeEffect = preset.effect;
      if (!_isLampOn) _isLampOn = true;
    });
    _showGestureFeedback('${preset.emoji} ${preset.name}');
  }

  @override
  Widget build(BuildContext context) {
    final effectiveColor = _isLampOn ? _baseColor : Colors.black;
    final effectiveBrightness = _isLampOn ? _brightness : 0.0;

    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedBuilder(
        animation: _animController,
        builder: (context, _) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (_isLocked) {
                _showGestureFeedback('🔒 Pantalla bloqueada. Mantén pulsado para desbloquear.');
                return;
              }
              setState(() {
                _showControls = !_showControls;
              });
            },
            onDoubleTap: () {
              if (_isLocked) return;
              _toggleLampPower();
            },
            onLongPress: () {
              setState(() {
                _isLocked = !_isLocked;
              });
              _showGestureFeedback(_isLocked ? '🔒 Pantalla Bloqueada' : '🔓 Pantalla Desbloqueada');
            },
            onVerticalDragUpdate: _onVerticalDragUpdate,
            onHorizontalDragUpdate: _onHorizontalDragUpdate,
            child: Stack(
              children: [
                // MASTER LAMP CANVAS
                Positioned.fill(
                  child: LampCanvas(
                    baseColor: effectiveColor,
                    brightness: effectiveBrightness,
                    intensity: _intensity,
                    effect: _activeEffect,
                    style: _activeStyle,
                    animationProgress: _animController.value,
                  ),
                ),

                // NIGHTSTAND DIGITAL CLOCK (Top Center)
                if (_isClockVisible && _isLampOn)
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 20,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: DigitalClock(
                        glowColor: _baseColor,
                      ),
                    ),
                  ),

                // GESTURE / STATUS HUD TOAST
                if (_gestureFeedbackText != null)
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 90,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white24, width: 1),
                        ),
                        child: Text(
                          _gestureFeedbackText!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),

                // FLOATING QUICK ACTIONS BAR (When controls sheet is closed)
                if (!_showControls)
                  Positioned(
                    bottom: MediaQuery.of(context).padding.bottom + 16,
                    left: 20,
                    right: 20,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: _isLampOn ? 'Apagar lámpara' : 'Encender lámpara',
                              icon: Icon(
                                _isLampOn ? Icons.lightbulb_rounded : Icons.lightbulb_outline_rounded,
                                color: _isLampOn ? Colors.amberAccent : Colors.white54,
                                size: 22,
                              ),
                              onPressed: _toggleLampPower,
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _showControls = true;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.tune_rounded, size: 16, color: Colors.white70),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Ajustes (${(_brightness * 100).round()}%)',
                                      style: const TextStyle(fontSize: 12, color: Colors.white),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: _isLocked ? 'Desbloquear pantalla' : 'Bloquear pantalla',
                              icon: Icon(
                                _isLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                                color: _isLocked ? Colors.amberAccent : Colors.white54,
                                size: 20,
                              ),
                              onPressed: () {
                                setState(() {
                                  _isLocked = !_isLocked;
                                });
                                _showGestureFeedback(
                                    _isLocked ? '🔒 Pantalla Bloqueada' : '🔓 Pantalla Desbloqueada');
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // EXPANDED GLASSMORPHIC CONTROLS PANEL
                if (_showControls && !_isLocked)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: LampControlsSheet(
                      brightness: _brightness,
                      intensity: _intensity,
                      baseColor: _baseColor,
                      kelvin: _kelvin,
                      colorControlMode: _colorControlMode,
                      activeEffect: _activeEffect,
                      activeStyle: _activeStyle,
                      isWakelockEnabled: _isWakelockEnabled,
                      isClockVisible: _isClockVisible,
                      sleepTimerMinutes: _sleepTimerMinutes,
                      remainingSleepTime: _remainingSleepTime,
                      isLampOn: _isLampOn,
                      onBrightnessChanged: (val) {
                        setState(() => _brightness = val);
                      },
                      onIntensityChanged: (val) {
                        setState(() => _intensity = val);
                      },
                      onColorChanged: (newColor) {
                        setState(() {
                          _baseColor = newColor;
                          _colorControlMode = ColorControlMode.custom;
                        });
                      },
                      onKelvinChanged: (newKelvin) {
                        setState(() {
                          _kelvin = newKelvin;
                          _baseColor = ColorTemperature.kelvinToColor(newKelvin);
                          _colorControlMode = ColorControlMode.temperature;
                        });
                      },
                      onColorControlModeChanged: (newMode) {
                        setState(() => _colorControlMode = newMode);
                      },
                      onPresetSelected: _handlePresetSelected,
                      onEffectChanged: (newEffect) {
                        setState(() => _activeEffect = newEffect);
                        _showGestureFeedback('Efecto: ${newEffect.displayName}');
                      },
                      onStyleChanged: (newStyle) {
                        setState(() => _activeStyle = newStyle);
                        _showGestureFeedback('Estilo: ${newStyle.displayName}');
                      },
                      onWakelockToggle: (val) {
                        setState(() => _isWakelockEnabled = val);
                        _updateWakelock();
                        _showGestureFeedback(val ? 'Pantalla siempre activa' : 'Bloqueo normal');
                      },
                      onClockToggle: (val) {
                        setState(() => _isClockVisible = val);
                      },
                      onSleepTimerSet: _setSleepTimer,
                      onToggleLampPower: _toggleLampPower,
                      onClose: () {
                        setState(() => _showControls = false);
                      },
                    ),
                  ),

                // LOCK OVERLAY BANNER (When screen locked)
                if (_isLocked)
                  Positioned(
                    bottom: MediaQuery.of(context).padding.bottom + 20,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: GestureDetector(
                        onLongPress: () {
                          setState(() => _isLocked = false);
                          _showGestureFeedback('🔓 Pantalla Desbloqueada');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.amberAccent.withValues(alpha: 0.4)),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.lock_rounded, size: 16, color: Colors.amberAccent),
                              SizedBox(width: 8),
                              Text(
                                'Modo Noche Bloqueado • Mantén presionado para desbloquear',
                                style: TextStyle(fontSize: 12, color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
