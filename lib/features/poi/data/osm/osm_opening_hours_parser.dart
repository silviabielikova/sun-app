import '../../model/opening_hours.dart';

const _dayIndex = {
  'mo': DateTime.monday,
  'tu': DateTime.tuesday,
  'we': DateTime.wednesday,
  'th': DateTime.thursday,
  'fr': DateTime.friday,
  'sa': DateTime.saturday,
  'su': DateTime.sunday,
};

class OsmOpeningHoursParser {
  const OsmOpeningHoursParser();

  /// Throws [FormatException] on unsupported or invalid input.
  OpeningHours parse(String input) {
    final days = <int, List<TimeRange>>{};

    // ';' separates rules – later rules override earlier ones for given days
    for (final raw in input.split(';')) {
      final group = raw.trim();
      if (group.isEmpty) continue;

      if (group.toLowerCase() == '24/7') {
        for (var d = DateTime.monday; d <= DateTime.sunday; d++) {
          days[d] = const [TimeRange(0, 1440)];
        }
        continue;
      }

      // ',' followed by a letter starts an additional rule within the group:
      //   "Mo-Th 17:00-24:00, Fr 17:00-01:00, Sa 15:00-01:00"
      // ranges for the same day accumulate; "off" clears the day.
      final groupDays = <int, List<TimeRange>>{};
      var pendingDays = '';

      // weekday-only chunk – "Mo" in "Mo,We 08:00-12:00"
      for (final chunk in group.split(RegExp(r',\s*(?=[A-Za-z])'))) {
        final timeMatch = _timePart.firstMatch(chunk);
        if (timeMatch == null) {
          pendingDays += '${chunk.trim()},';
          continue;
        }

        var dayPart = pendingDays + chunk.substring(0, timeMatch.start).trim();
        pendingDays = '';
        if (dayPart.endsWith(',')) {
          dayPart = dayPart.substring(0, dayPart.length - 1);
        }

        final weekdays = _parseDays(dayPart);
        final ranges = _parseTimes(timeMatch.group(1)!.trim());
        for (final d in weekdays) {
          groupDays[d] = ranges.isEmpty
              ? const []
              : [...?groupDays[d], ...ranges];
        }
      }

      if (pendingDays.isNotEmpty) {
        throw FormatException('Unsupported rule: "$group"');
      }
      days.addAll(groupDays);
    }
    return OpeningHours(days);
  }

  // "<times>" or "off"/"closed" at the end of a rule
  static final _timePart = RegExp(
    r'(off|closed|\d{1,2}:\d{2}.*)$',
    caseSensitive: false,
  );

  /// Like [parse] but returns null on null, empty, or unsupported input.
  OpeningHours? tryParse(String? input) {
    if (input == null || input.trim().isEmpty) return null;
    try {
      return parse(input);
    } on FormatException {
      return null;
    }
  }

  List<int> _parseDays(String s) {
    if (s.isEmpty) {
      return [for (var d = DateTime.monday; d <= DateTime.sunday; d++) d];
    }

    final result = <int>{};
    for (final part in s.split(',')) {
      final p = part.trim();
      if (p.contains('-')) {
        final bounds = p.split('-').map((e) => e.trim()).toList();
        if (bounds.length != 2) throw FormatException('Bad day range: "$part"');
        final from = _day(bounds[0]);
        final to = _day(bounds[1]);
        var d = from;
        result.add(d);
        while (d != to) {
          d = d % 7 + 1;
          result.add(d);
        }
      } else {
        result.add(_day(p));
      }
    }
    return result.toList()..sort();
  }

  int _day(String token) {
    final d = _dayIndex[token.toLowerCase()];
    if (d == null) throw FormatException('Unsupported weekday: "$token"');
    return d;
  }

  List<TimeRange> _parseTimes(String s) {
    final lower = s.toLowerCase();
    if (lower == 'off' || lower == 'closed') return const [];

    final re = RegExp(r'^(\d{1,2}):(\d{2})\s*-\s*(\d{1,2}):(\d{2})$');
    final out = <TimeRange>[];
    for (final part in s.split(',')) {
      final m = re.firstMatch(part.trim());
      if (m == null) throw FormatException('Bad time range: "$part"');
      final start = int.parse(m[1]!) * 60 + int.parse(m[2]!);
      var end = int.parse(m[3]!) * 60 + int.parse(m[4]!);
      // start must be within the day, end may extend past midnight
      if (start >= 1440 ||
          end > 2880 ||
          int.parse(m[2]!) > 59 ||
          int.parse(m[4]!) > 59) {
        throw FormatException('Time out of range: "$part"');
      }
      if (end <= start) end += 1440;
      out.add(TimeRange(start, end));
    }
    return out;
  }
}
