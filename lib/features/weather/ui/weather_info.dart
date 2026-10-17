import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/weather/model/weather_snapshot.dart';

class WeatherInfo extends StatelessWidget {
  const WeatherInfo({super.key, this.weather});

  final WeatherSnapshot? weather;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final condition = weather?.condition.name ?? 'No info';
    final temperature = weather != null
        ? '${weather!.temperatureC.round()} °C'
        : '--';

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //TODO: print condition icon/localized name
            Text(condition, style: textTheme.labelMedium),
            Text(temperature, style: textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}
