import 'dart:async';
import 'package:flutter/material.dart';

class DigitalClock extends StatefulWidget {
  final bool showSeconds;
  final bool is24Hour;
  final Color glowColor;

  const DigitalClock({
    super.key,
    this.showSeconds = false,
    this.is24Hour = true,
    this.glowColor = Colors.white,
  });

  @override
  State<DigitalClock> createState() => _DigitalClockState();
}

class _DigitalClockState extends State<DigitalClock> {
  late Timer _timer;
  DateTime _currentTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatNumber(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    int hour = _currentTime.hour;
    String period = '';
    if (!widget.is24Hour) {
      period = hour >= 12 ? ' PM' : ' AM';
      hour = hour % 12;
      if (hour == 0) hour = 12;
    }

    final timeString = '${_formatNumber(hour)}:${_formatNumber(_currentTime.minute)}';
    final secondsString = widget.showSeconds ? ':${_formatNumber(_currentTime.second)}' : '';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            timeString,
            style: TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w300,
              letterSpacing: 2,
              color: Colors.white.withValues(alpha: 0.88),
              shadows: [
                Shadow(
                  color: widget.glowColor.withValues(alpha: 0.45),
                  blurRadius: 16,
                ),
              ],
            ),
          ),
          if (widget.showSeconds)
            Text(
              secondsString,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w200,
                color: Colors.white.withValues(alpha: 0.6),
              ),
            ),
          if (period.isNotEmpty)
            Text(
              period,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
        ],
      ),
    );
  }
}
