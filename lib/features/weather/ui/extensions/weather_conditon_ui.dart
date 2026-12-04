import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../l10n/app_localizations.dart';
import '../../model/weather_condition.dart';

extension WeatherConditionUi on WeatherCondition {
  String displayName(AppLocalizations l10n) => switch (this) {
    WeatherCondition.clear => l10n.weatherClear,
    WeatherCondition.partlyCloudy => l10n.weatherPartlyCloudy,
    WeatherCondition.cloudy => l10n.weatherCloudy,
    WeatherCondition.fog => l10n.weatherFog,
    WeatherCondition.rain => l10n.weatherRain,
    WeatherCondition.sleet => l10n.weatherSleet,
    WeatherCondition.snow => l10n.weatherSnow,
    WeatherCondition.thunder => l10n.weatherThunder,
  };

  IconData get icon => switch (this) {
    WeatherCondition.clear => Symbols.sunny,
    WeatherCondition.partlyCloudy => Symbols.partly_cloudy_day,
    WeatherCondition.cloudy => Symbols.cloud,
    WeatherCondition.fog => Symbols.foggy,
    WeatherCondition.rain => Symbols.rainy,
    WeatherCondition.sleet => Symbols.weather_mix,
    WeatherCondition.snow => Symbols.weather_snowy,
    WeatherCondition.thunder => Symbols.thunderstorm,
  };
}