import 'package:flutter/material.dart';

class TimePicker extends StatelessWidget {
  const TimePicker({super.key, required this.time, required this.onChanged});

  final ValueChanged<TimeOfDay> onChanged;
  final TimeOfDay time;

  static const int _step = 30;
  static const int _maxMinutes = 24 * 60 - 1;
  static const int _divisions = _maxMinutes ~/ _step;


  String get _label {
    final hours = (time.hour).toString().padLeft(2, '0');
    final mins = (time.minute).toString().padLeft(2, '0');
    return '$hours:$mins';
  }

  int get _minutes => time.hour * 60 + time.minute;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Expanded(
              child: Slider(
                value: _minutes.toDouble(),
                min: 0,
                max: _maxMinutes.toDouble(),
                divisions: _divisions,
                onChanged: (value) {
                  final snapped = (value / _step).round() * _step;
                  final clamped = snapped..clamp(0, _maxMinutes);
                  onChanged(TimeOfDay(hour: clamped ~/ 60, minute: _minutes % 60));
                },
              ),
            ),
            Text(_label, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}