import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/weather/model/weather_snapshot.dart';
import 'package:flutter_test_project/features/weather/ui/extensions/weather_conditon_ui.dart';

import '../../../l10n/app_localizations.dart';

class WeatherInfo extends StatelessWidget {
  const WeatherInfo({super.key, this.weather});

  final WeatherSnapshot? weather;

  static const double _width = 150;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    final l10n = AppLocalizations.of(context)!;

    final condition =
        weather?.condition.displayName(l10n) ?? l10n.noWeatherAvailable;
    final temperature = weather != null
        ? '${weather!.temperatureC.round()} °C'
        : '-- °C';

    return Card(
      elevation: 6,
      shadowColor: theme.colorScheme.shadow,
      child: SizedBox(
        width: _width,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //TODO: print condition icon
              Text(
                condition,
                style: textTheme.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                temperature,
                style: textTheme.titleLarge?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
