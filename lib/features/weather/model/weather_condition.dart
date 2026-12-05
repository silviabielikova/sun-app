import 'package:flutter_test_project/features/weather/model/weather_comfort.dart';

enum WeatherCondition {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  rain,
  sleet,
  snow,
  thunder;

  WeatherComfort get comfort => switch (this) {
    clear => WeatherComfort.sunny,
    partlyCloudy => WeatherComfort.partlySunny,
    cloudy => WeatherComfort.cloudy,
    fog || rain || sleet || snow || thunder => WeatherComfort.badWeather,
  };
}
