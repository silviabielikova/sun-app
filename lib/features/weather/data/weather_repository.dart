import '../../../types/lat_lon.dart';
import '../../../types/result.dart';
import '../model/weather_forecast.dart';

abstract class WeatherRepository {
  Future<Result<WeatherForecast>> getTodayForecast({
    required LatLon location,
  });
}