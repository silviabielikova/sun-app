import 'package:flutter/foundation.dart';

@immutable
class TimeRange {
  final int start;
  final int end;

  const TimeRange(this.start, this.end)
    : assert(start >= 0 && start < 1440),
      assert(end > start && end <= 2880);

  bool get crossesMidnight => end > 1440;

  @override
  String toString() {
    String fmt(int m) {
      final v = m == 1440 ? 1440 : m % 1440;
      return '${(v ~/ 60).toString().padLeft(2, '0')}:'
          '${(v % 60).toString().padLeft(2, '0')}';
    }

    return '${fmt(start)}-${fmt(end)}';
  }
}

@immutable
class OpeningHours {
  final Map<int, List<TimeRange>> _days;

  OpeningHours(Map<int, List<TimeRange>> ranges)
    : _days = Map.unmodifiable({
        for (var d = DateTime.monday; d <= DateTime.sunday; d++)
          d: List<TimeRange>.unmodifiable(ranges[d] ?? const []),
      });

  List<TimeRange> rangesFor(int weekday) => _days[weekday]!;

  bool isOpenAt(DateTime dt) {
    final minute = dt.hour * 60 + dt.minute;
    final today = dt.weekday;
    final yesterday = today == DateTime.monday ? DateTime.sunday : today - 1;

    for (final r in _days[today]!) {
      if (minute >= r.start && minute < r.end) return true;
    }

    for (final r in _days[yesterday]!) {
      if (r.crossesMidnight && minute < r.end - 1440) return true;
    }
    return false;
  }

  @override
  String toString() {
    return 'OpeningHours{_days: $_days}';
  }
}
