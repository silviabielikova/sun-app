import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/weather/model/weather_snapshot.dart';
import 'package:flutter_test_project/features/weather/ui/extensions/weather_conditon_ui.dart';

import '../../../l10n/app_localizations.dart';

class WeatherInfo extends StatelessWidget {
  const WeatherInfo({super.key, this.weather});

  final WeatherSnapshot? weather;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final l10n = AppLocalizations.of(context)!;

    final current = weather;
    final conditionLabel =
        current?.condition.displayName(l10n) ?? l10n.noWeatherAvailable;
    final temperature = current != null
        ? '${current.temperatureC.round()} °C'
        : '-- °C';

    return Card(
      elevation: 6,
      shadowColor: theme.colorScheme.shadow,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 120, maxWidth: 180),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                conditionLabel,
                style: textTheme.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  if (current != null) Icon(current.condition.icon, size: 24),
                  Text(
                    temperature,
                    style: textTheme.titleLarge?.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    maxLines: 1,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
