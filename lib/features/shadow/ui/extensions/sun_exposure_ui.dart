import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/theme/feature_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../model/sun_exposure.dart';

extension SunExposureUi on SunExposure {
  IconData get icon => switch (this) {
    SunExposure.sunny => Symbols.sunny,
    SunExposure.partlyShaded => Symbols.partly_cloudy_day,
    SunExposure.shaded => Symbols.cloud,
    SunExposure.unknown => Symbols.help,
  };

  Color color(FeatureColors colors) => switch (this) {
    SunExposure.sunny => colors.sun,
    SunExposure.partlyShaded => colors.partlyShaded,
    SunExposure.shaded => colors.shade,
    SunExposure.unknown => colors.unknown,
  };

  String displayName(AppLocalizations l10n) => switch (this) {
    SunExposure.sunny => l10n.sunExposureSunny,
    SunExposure.partlyShaded => l10n.sunExposurePartlyShaded,
    SunExposure.shaded => l10n.sunExposureShaded,
    SunExposure.unknown => l10n.sunExposureUnknown,
  };
}
