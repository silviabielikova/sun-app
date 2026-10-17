import 'weather_condition.dart';

class WeatherSnapshot {
  const WeatherSnapshot({
    required this.at,
    required this.temperatureC,
    required this.cloudCoverPercent,
    required this.condition,
    this.precipitationMm,
    this.windSpeedMs,
  });

  final DateTime at;
  final double temperatureC;
  final double cloudCoverPercent;
  final WeatherCondition condition;
  final double? precipitationMm;
  final double? windSpeedMs;

  @override
  String toString() {
    return 'WeatherSnapshot{at: $at, temperatureC: $temperatureC, cloudCoverPercent: $cloudCoverPercent, condition: $condition, precipitationMm: $precipitationMm, windSpeedMs: $windSpeedMs}';
  }
}
