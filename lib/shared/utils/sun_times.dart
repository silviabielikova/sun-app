import 'package:daylight/daylight.dart';
import 'package:flutter/material.dart';

import '../../types/lat_lon.dart';

class SunTimes {
  const SunTimes({required this.sunrise, required this.sunset});

  final DateTime sunrise;
  final DateTime sunset;

  TimeOfDay get sunriseTime => TimeOfDay.fromDateTime(sunrise);

  TimeOfDay get sunsetTime => TimeOfDay.fromDateTime(sunset);

  bool isNight(DateTime time) => time.isBefore(sunrise) || time.isAfter(sunset);

  static SunTimes calculate({
    required LatLon location,
    required DateTime date,
  }) {
    final calculator = DaylightCalculator(
      DaylightLocation(location.latitude, location.longitude),
    );
    final result = calculator.calculateForDay(date, Zenith.official);
    final dayStart = DateTime(date.year, date.month, date.day);

    return SunTimes(
      sunrise:
          result.sunrise?.toLocal() ?? dayStart.add(const Duration(hours: 6)),
      sunset:
          result.sunset?.toLocal() ?? dayStart.add(const Duration(hours: 20)),
    );
  }
}
