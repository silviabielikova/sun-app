import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/model/opening_hours.dart';

import '../../../../shared/extensions/time_of_day_formatting.dart';

class OpeningHoursInfo extends StatelessWidget {
  const OpeningHoursInfo({super.key, required this.openingHours});

  final OpeningHours openingHours;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (
          var weekday = DateTime.monday;
          weekday <= DateTime.sunday;
          weekday++
        )
          _DayRow(
            label: _dayName(context, weekday),
            hours: _formatRanges(openingHours.rangesFor(weekday)),
          ),
      ],
    );
  }

  static String _dayName(BuildContext context, int weekday) {
    return switch (weekday) {
      DateTime.monday => 'Monday',
      DateTime.tuesday => 'Tuesday',
      DateTime.wednesday => 'Wednesday',
      DateTime.thursday => 'Thursday',
      DateTime.friday => 'Friday',
      DateTime.saturday => 'Saturday',
      DateTime.sunday => 'Sunday',
      _ => throw ArgumentError.value(weekday, 'weekday'),
    };
  }

  static String _formatRanges(List<TimeRange> ranges) {
    if (ranges.isEmpty) return 'Closed';
    return ranges
        .map(
          (r) =>
              '${_timeOfDay(r.start).formatted} – ${_timeOfDay(r.end).formatted}',
        )
        .join('\n');
  }

  static TimeOfDay _timeOfDay(int minutes) {
    final m = minutes % 1440;
    return TimeOfDay(hour: m ~/ 60, minute: m % 60);
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.label, required this.hours});

  final String label;
  final String hours;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label)),
          Text(hours, textAlign: TextAlign.end),
        ],
      ),
    );
  }
}
