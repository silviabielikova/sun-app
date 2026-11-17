import 'package:flutter/material.dart';

import '../extensions/time_of_day_formatting.dart';

class TimePicker extends StatelessWidget {
  const TimePicker({
    super.key,
    required this.time,
    required this.onChanged,
    this.step = 30,
  }) : assert(step > 0 && step <= 24 * 60, 'step must be between 1 and 1440');

  final ValueChanged<TimeOfDay> onChanged;
  final TimeOfDay time;
  final int step;

  int get _maxMinutes => ((24 * 60 - 1) ~/ step) * step;

  int get _divisions => _maxMinutes ~/ step;

  int _toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;

  int _snap(num minutes) =>
      ((minutes / step).round() * step).clamp(0, _maxMinutes).toInt();

  TimeOfDay _fromMinutes(int minutes) =>
      TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);

  @override
  Widget build(BuildContext context) {
    final snappedNow = _snap(_toMinutes(TimeOfDay.now()));
    final snappedSelected = _snap(_toMinutes(time));
    final isNow = snappedSelected == snappedNow;

    return SizedBox(
      height: kMinInteractiveDimension,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Expanded(
              child: Slider(
                value: snappedSelected.toDouble(),
                min: 0,
                max: _maxMinutes.toDouble(),
                divisions: _divisions,
                onChanged: (value) => onChanged(_fromMinutes(_snap(value))),
              ),
            ),
            TextButton(
              onPressed: isNow
                  ? null
                  : () => onChanged(_fromMinutes(snappedNow)),
              style: TextButton.styleFrom(
                disabledForegroundColor: Theme.of(context).colorScheme.primary,
                textStyle: Theme.of(context).textTheme.bodyLarge
              ),
              child: Text(time.formatted),
            ),
          ],
        ),
      ),
    );
  }
}
