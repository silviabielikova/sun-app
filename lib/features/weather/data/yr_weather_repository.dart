import 'package:flutter_test_project/features/weather/data/weather_repository.dart';
import 'package:http_parser/http_parser.dart';

import '../../../../types/lat_lon.dart';
import '../../../../types/result.dart';
import '../model/weather_condition.dart';
import '../model/weather_forecast.dart';
import '../model/weather_snapshot.dart';
import 'yr_service.dart';

class _CacheEntry {
  _CacheEntry({
    required this.forecast,
    required this.expiresAt,
    required this.lastModified,
    required this.day,
  });

  final WeatherForecast forecast;
  final DateTime expiresAt;
  final String? lastModified;

  final DateTime day;
}

class YrWeatherRepository implements WeatherRepository {
  YrWeatherRepository({required YrService service, DateTime Function()? clock})
    : _service = service,
      _clock = clock ?? DateTime.now;

  final YrService _service;
  final DateTime Function() _clock;
  final _cache = <String, _CacheEntry>{};

  static const _fallbackTtl = Duration(minutes: 30);

  @override
  Future<Result<WeatherForecast>> getTodayForecast({
    required LatLon location,
  }) async {
    final now = _clock().toLocal();
    final today = DateTime(now.year, now.month, now.day);

    final key =
        '${location.latitude.toStringAsFixed(2)},'
        '${location.longitude.toStringAsFixed(2)}';

    final cached = _cache[key];
    if (cached != null &&
        cached.day == today &&
        now.isBefore(cached.expiresAt)) {
      return Result<WeatherForecast>.ok(cached.forecast);
    }

    final usable = (cached != null && cached.day == today) ? cached : null;

    final result = await _service.fetchForecast(
      lat: location.latitude,
      lon: location.longitude,
      ifModifiedSince: usable?.lastModified,
    );

    return switch (result) {
      Ok(:final value) => _onResponse(key, usable, value, now, today),
      Error(:final error) =>
        usable != null
            ? Result<WeatherForecast>.ok(usable.forecast)
            : Result<WeatherForecast>.error(error),
    };
  }

  Result<WeatherForecast> _onResponse(
    String key,
    _CacheEntry? usable,
    YrResponse response,
    DateTime now,
    DateTime today,
  ) {
    final expiresAt = _parseExpires(response.expires) ?? now.add(_fallbackTtl);
    final safeExpiresAt = expiresAt.isAfter(now)
        ? expiresAt
        : now.add(_fallbackTtl);

    final json = response.json;

    if (json == null) {
      if (usable == null) {
        return Result<WeatherForecast>.error(
          Exception('Yr returned 304 without a cached forecast'),
        );
      }
      _cache[key] = _CacheEntry(
        forecast: usable.forecast,
        expiresAt: safeExpiresAt,
        lastModified: response.lastModified ?? usable.lastModified,
        day: today,
      );
      return Result<WeatherForecast>.ok(usable.forecast);
    }

    try {
      final forecast = _buildToday(json, today);
      _cache[key] = _CacheEntry(
        forecast: forecast,
        expiresAt: safeExpiresAt,
        lastModified: response.lastModified,
        day: today,
      );
      return Result<WeatherForecast>.ok(forecast);
    } catch (e) {
      return Result<WeatherForecast>.error(
        Exception('Failed to parse Yr response: $e'),
      );
    }
  }

  WeatherForecast _buildToday(Map<String, dynamic> json, DateTime today) {
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final series =
        ((json['properties'] as Map<String, dynamic>)['timeseries'] as List)
            .cast<Map<String, dynamic>>();

    final snapshots = <WeatherSnapshot>[];
    for (final entry in series) {
      final snapshot = _parse(entry);
      if (snapshot == null) continue;

      final local = snapshot.at.toLocal();
      if (local.isBefore(today)) continue;
      if (!local.isBefore(tomorrow)) break;
      snapshots.add(snapshot);
    }
    return WeatherForecast(snapshots);
  }

  WeatherSnapshot? _parse(Map<String, dynamic> entry) {
    final time = DateTime.tryParse(entry['time'] as String? ?? '');
    if (time == null) return null;

    final data = entry['data'] as Map<String, dynamic>?;
    final instant = data?['instant'] as Map<String, dynamic>?;
    final details = instant?['details'] as Map<String, dynamic>?;
    if (details == null) return null;

    final temperature = (details['air_temperature'] as num?)?.toDouble();
    final cloud = (details['cloud_area_fraction'] as num?)?.toDouble();
    if (temperature == null || cloud == null) return null;

    final next = data?['next_1_hours'] as Map<String, dynamic>?;
    final symbol =
        (next?['summary'] as Map<String, dynamic>?)?['symbol_code'] as String?;
    final precipitation =
        (next?['details'] as Map<String, dynamic>?)?['precipitation_amount']
            as num?;

    return WeatherSnapshot(
      at: time.toUtc(),
      temperatureC: temperature,
      cloudCoverPercent: cloud,
      condition: _condition(symbol),
      precipitationMm: precipitation?.toDouble(),
      windSpeedMs: (details['wind_speed'] as num?)?.toDouble(),
    );
  }

  WeatherCondition _condition(String? symbol) {
    final s = symbol?.split('_').first ?? '';
    if (s.contains('thunder')) return WeatherCondition.thunder;
    if (s.contains('sleet')) return WeatherCondition.sleet;
    if (s.contains('snow')) return WeatherCondition.snow;
    if (s.contains('rain')) return WeatherCondition.rain;
    if (s == 'fog') return WeatherCondition.fog;
    if (s == 'clearsky' || s == 'fair') return WeatherCondition.clear;
    if (s == 'partlycloudy') return WeatherCondition.partlyCloudy;
    return WeatherCondition.cloudy;
  }

  DateTime? _parseExpires(String? value) {
    if (value == null) return null;
    try {
      return parseHttpDate(value);
    } on FormatException {
      return null;
    }
  }
}
