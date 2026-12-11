import 'package:flutter/material.dart';

import '../../model/weather_comfort.dart';

extension WeatherComfortUi on WeatherComfort {
  Color iconColor(ColorScheme scheme) =>
      switch (this) {
        WeatherComfort.sunny ||
        WeatherComfort.partlySunny ||
        WeatherComfort.cloudy => scheme.onSurface,
        WeatherComfort.badWeather => scheme.onErrorContainer,
      };
}
