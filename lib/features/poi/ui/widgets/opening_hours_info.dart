import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/model/opening_hours.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/extensions/time_of_day_formatting.dart';

class OpeningHoursInfo extends StatelessWidget {
  const OpeningHoursInfo({super.key, required this.openingHours});

  final OpeningHours openingHours;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          for (
            var weekday = DateTime.monday;
            weekday <= DateTime.sunday;
            weekday++
          )
            _DayRow(
              label: _dayName(l10n, weekday),
              hours: _formatRanges(l10n, openingHours.rangesFor(weekday)),
            ),
        ],
      ),
    );
  }

  static String _dayName(AppLocalizations l10n, int weekday) {
    return switch (weekday) {
      DateTime.monday => l10n.weekdayMonday,
      DateTime.tuesday => l10n.weekdayTuesday,
      DateTime.wednesday => l10n.weekdayWednesday,
      DateTime.thursday => l10n.weekdayThursday,
      DateTime.friday => l10n.weekdayFriday,
      DateTime.saturday => l10n.weekdaySaturday,
      DateTime.sunday => l10n.weekdaySunday,
      _ => throw ArgumentError.value(weekday, 'weekday'),
    };
  }

  static String _formatRanges(AppLocalizations l10n, List<TimeRange> ranges) {
    if (ranges.isEmpty) return l10n.openingHoursClosed;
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
