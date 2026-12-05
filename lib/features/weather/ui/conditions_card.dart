import 'package:flutter/material.dart';
import 'package:flutter_test_project/core/theme/feature_colors.dart';
import 'package:flutter_test_project/features/weather/model/weather_snapshot.dart';
import 'package:flutter_test_project/features/weather/ui/extensions/weather_comfort_ui.dart';
import 'package:flutter_test_project/features/weather/ui/extensions/weather_conditon_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/extensions/time_of_day_formatting.dart';
import '../../../../shared/utils/sun_times.dart';

class ConditionsCard extends StatelessWidget {
  const ConditionsCard({
    super.key,
    required this.sunTimes,
    this.weather,
    this.isNight = false,
  });

  static const double _cardWidth = 180;
  static const double _elevation = 6;
  static const double _iconBoxPadding = 6;
  static const double _iconBoxRadius = 8;
  static const double _weatherIconSize = 20;
  static const double _sunIconSize = 14;
  static const double _rowSpacing = 8;
  static const double _sunItemSpacing = 3;
  static const double _columnSpacing = 4;
  static const EdgeInsets _cardPadding = EdgeInsets.symmetric(
    horizontal: 12,
    vertical: 8,
  );

  final SunTimes sunTimes;
  final WeatherSnapshot? weather;
  final bool isNight;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: _elevation,
      shadowColor: colorScheme.shadow,
      child: SizedBox(
        width: _cardWidth,
        child: Padding(
          padding: _cardPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: _columnSpacing,
            children: [
              _buildConditionLabel(context),
              _buildMainRow(context),
              _buildSunTimesRow(
                context,
                sunTimes.sunriseTime,
                sunTimes.sunsetTime,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConditionLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = isNight
        ? l10n.night
        : weather?.condition.displayName(l10n) ?? l10n.noWeatherAvailable;

    return Text(
      label,
      style: Theme.of(context).textTheme.labelMedium,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildMainRow(BuildContext context) {
    final current = weather;

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _rowSpacing,
      children: [
        if (isNight)
          _buildNightIcon(context)
        else if (current != null)
          _buildWeatherIcon(context, current)
        else
          _buildUnavailableIcon(context),
        _buildTemperature(context),
      ],
    );
  }

  Widget _buildNightIcon(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return _buildIconBadge(
      backgroundColor: colorScheme.secondaryContainer,
      iconColor: colorScheme.onSecondaryContainer,
      icon: Icons.bedtime_outlined,
    );
  }

  Widget _buildWeatherIcon(BuildContext context, WeatherSnapshot current) {
    final colorScheme = Theme.of(context).colorScheme;
    final featureColors = context.featureColors;
    final comfort = current.condition.comfort;

    return _buildIconBadge(
      backgroundColor: comfort.containerColor(featureColors, colorScheme),
      gradient: comfort.containerGradient(featureColors),
      iconColor: comfort.onContainerColor(featureColors, colorScheme),
      icon: current.condition.icon,
    );
  }

  Widget _buildUnavailableIcon(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return _buildIconBadge(
      backgroundColor: colorScheme.surfaceContainerHighest,
      iconColor: colorScheme.onSurfaceVariant,
      icon: Symbols.cloud_off,
    );
  }

  Widget _buildIconBadge({
    Color? backgroundColor,
    Gradient? gradient,
    required Color iconColor,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(_iconBoxPadding),
      decoration: BoxDecoration(
        color: backgroundColor,
        gradient: gradient,
        borderRadius: BorderRadius.circular(_iconBoxRadius),
      ),
      child: Icon(icon, size: _weatherIconSize, color: iconColor),
    );
  }

  Widget _buildTemperature(BuildContext context) {
    final temp = weather?.temperatureC;
    final temperature = temp != null ? '${temp.round()} °C' : '-- °C';

    return Text(
      temperature,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      maxLines: 1,
    );
  }

  Widget _buildSunTimesRow(
      BuildContext context,
      TimeOfDay sunrise,
      TimeOfDay sunset,
      ) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _rowSpacing,
      children: [
        _SunTimeItem(
          icon: Symbols.wb_twilight,
          label: sunrise.formatted,
          style: style,
        ),
        _SunTimeItem(
          icon: Symbols.bedtime,
          label: sunset.formatted,
          style: style,
        ),
      ],
    );
  }
}

class _SunTimeItem extends StatelessWidget {
  const _SunTimeItem({
    required this.icon,
    required this.label,
    required this.style,
  });

  final IconData icon;
  final String label;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ConditionsCard._sunItemSpacing,
      children: [
        Icon(icon, size: ConditionsCard._sunIconSize, color: style?.color),
        Text(label, style: style),
      ],
    );
  }
}
