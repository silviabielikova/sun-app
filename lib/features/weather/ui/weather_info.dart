import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/weather/model/weather_snapshot.dart';

class WeatherInfo extends StatelessWidget {
  const WeatherInfo({super.key, this.weather});

  final WeatherSnapshot? weather;

  static const double _width = 100;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    final condition = weather?.condition.name ?? 'No info';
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
              //TODO: print condition icon/localized name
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
