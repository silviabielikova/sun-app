import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/model/opening_hours.dart';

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
    return weekday.toString();
  }

  static String _formatRanges(List<TimeRange> ranges) {
    if (ranges.isEmpty) return 'Closed';
    return ranges
        .map((r) => '${_formatMinutes(r.start)} – ${_formatMinutes(r.end)}')
        .join('\n');
  }

  static String _formatMinutes(int minutes) {
    final m = minutes % 1440;
    final hours = (m ~/ 60).toString().padLeft(2, '0');
    final mins = (m % 60).toString().padLeft(2, '0');
    return '$hours:$mins';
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
