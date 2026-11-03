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

  int get _minutes => time.hour * 60 + time.minute;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: kMinInteractiveDimension,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            Expanded(
              child: Slider(
                value: ((_minutes / step).round() * step)
                    .clamp(0, _maxMinutes)
                    .toDouble(),
                min: 0,
                max: _maxMinutes.toDouble(),
                divisions: _divisions,
                onChanged: (value) {
                  final snappedMinutes = ((value / step).round() * step)
                      .clamp(0, _maxMinutes)
                      .toInt();
                  onChanged(
                    TimeOfDay(
                      hour: snappedMinutes ~/ 60,
                      minute: snappedMinutes % 60,
                    ),
                  );
                },
              ),
            ),
            Text(time.formatted, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}