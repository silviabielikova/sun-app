import 'package:flutter/material.dart';

import 'weather_snapshot.dart';

class WeatherForecast {
  const WeatherForecast(this.snapshots);

  final List<WeatherSnapshot> snapshots;

  static const _stepMinutes = 60;

  bool get isEmpty => snapshots.isEmpty;

  WeatherSnapshot? at(TimeOfDay time) {
    final target = time.hour * 60 + time.minute;

    WeatherSnapshot? best;
    var bestMinutes = -1;

    for (final s in snapshots) {
      final local = s.at.toLocal();
      final minutes = local.hour * 60 + local.minute;
      if (minutes <= target && minutes > bestMinutes) {
        best = s;
        bestMinutes = minutes;
      }
    }

    if (best == null || target - bestMinutes >= _stepMinutes) return null;
    return best;
  }

  @override
  String toString() => 'WeatherForecast{snapshots: $snapshots}';
}