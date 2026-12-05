import 'package:flutter/material.dart';

import '../../../../core/theme/feature_colors.dart';
import '../../model/weather_comfort.dart';

extension WeatherComfortUi on WeatherComfort {
  Color? containerColor(FeatureColors colors, ColorScheme scheme) =>
      switch (this) {
        WeatherComfort.sunny => colors.sun,
        WeatherComfort.partlySunny => null,
        WeatherComfort.cloudy => colors.shade,
        WeatherComfort.badWeather => scheme.errorContainer,
      };

  Gradient? containerGradient(FeatureColors colors) => switch (this) {
    WeatherComfort.partlySunny => colors.partlyShadedGradient,
    _ => null,
  };

  Color onContainerColor(FeatureColors colors, ColorScheme scheme) =>
      switch (this) {
        WeatherComfort.sunny ||
        WeatherComfort.partlySunny ||
        WeatherComfort.cloudy => colors.onSunShade,
        WeatherComfort.badWeather => scheme.onErrorContainer,
      };
}
