import '../../../types/lat_lon.dart';
import '../../../types/result.dart';
import '../model/weather_condition.dart';
import '../model/weather_forecast.dart';
import '../model/weather_snapshot.dart';
import 'weather_repository.dart';

class MockWeatherRepository implements WeatherRepository {
  MockWeatherRepository({this.year = 2026});

  final int year;

  @override
  Future<Result<WeatherForecast>> getTodayForecast({
    required LatLon location,
  }) async {
    final forecast = WeatherForecast([
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 0, 0),
        temperatureC: 15.0,
        cloudCoverPercent: 20.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 2.0,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 1, 0),
        temperatureC: 14.5,
        cloudCoverPercent: 20.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 2.0,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 2, 0),
        temperatureC: 14.0,
        cloudCoverPercent: 25.0,
        condition: WeatherCondition.partlyCloudy,
        precipitationMm: 0.0,
        windSpeedMs: 1.8,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 3, 0),
        temperatureC: 13.5,
        cloudCoverPercent: 30.0,
        condition: WeatherCondition.partlyCloudy,
        precipitationMm: 0.0,
        windSpeedMs: 1.5,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 4, 0),
        temperatureC: 13.0,
        cloudCoverPercent: 40.0,
        condition: WeatherCondition.fog,
        precipitationMm: 0.0,
        windSpeedMs: 1.2,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 5, 0),
        temperatureC: 13.5,
        cloudCoverPercent: 45.0,
        condition: WeatherCondition.fog,
        precipitationMm: 0.0,
        windSpeedMs: 1.5,
      ),

      WeatherSnapshot(
        at: DateTime(year, 9, 20, 6, 0),
        temperatureC: 14.5,
        cloudCoverPercent: 30.0,
        condition: WeatherCondition.partlyCloudy,
        precipitationMm: 0.0,
        windSpeedMs: 2.0,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 7, 0),
        temperatureC: 16.0,
        cloudCoverPercent: 15.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 2.2,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 8, 0),
        temperatureC: 18.0,
        cloudCoverPercent: 10.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 2.5,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 9, 0),
        temperatureC: 20.0,
        cloudCoverPercent: 10.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 2.8,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 10, 0),
        temperatureC: 22.0,
        cloudCoverPercent: 15.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 3.0,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 11, 0),
        temperatureC: 23.5,
        cloudCoverPercent: 20.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 3.2,
      ),

      WeatherSnapshot(
        at: DateTime(year, 9, 20, 12, 0),
        temperatureC: 25.0,
        cloudCoverPercent: 25.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 3.5,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 13, 0),
        temperatureC: 25.5,
        cloudCoverPercent: 30.0,
        condition: WeatherCondition.partlyCloudy,
        precipitationMm: 0.0,
        windSpeedMs: 3.8,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 14, 0),
        temperatureC: 24.5,
        cloudCoverPercent: 45.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 4.2,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 15, 0),
        temperatureC: 23.0,
        cloudCoverPercent: 70.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 5.5,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 16, 0),
        temperatureC: 20.5,
        cloudCoverPercent: 85.0,
        condition: WeatherCondition.clear,
        precipitationMm: 2.4,
        windSpeedMs: 8.0,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 17, 0),
        temperatureC: 18.0,
        cloudCoverPercent: 100.0,
        condition: WeatherCondition.thunder,
        precipitationMm: 12.5,
        windSpeedMs: 14.0,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 18, 0),
        temperatureC: 21.0,
        cloudCoverPercent: 10.0,
        condition: WeatherCondition.thunder,
        precipitationMm: 0.0,
        windSpeedMs: 2.5,
      ),

      WeatherSnapshot(
        at: DateTime(year, 9, 20, 19, 0),
        temperatureC: 19.5,
        cloudCoverPercent: 10.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 2.0,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 20, 0),
        temperatureC: 18.0,
        cloudCoverPercent: 15.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 1.8,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 21, 0),
        temperatureC: 17.0,
        cloudCoverPercent: 15.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 1.5,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 22, 0),
        temperatureC: 16.0,
        cloudCoverPercent: 20.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 1.5,
      ),
      WeatherSnapshot(
        at: DateTime(year, 9, 20, 23, 0),
        temperatureC: 15.5,
        cloudCoverPercent: 20.0,
        condition: WeatherCondition.clear,
        precipitationMm: 0.0,
        windSpeedMs: 1.5,
      ),
    ]);

    return Result.ok(forecast);
  }
}
