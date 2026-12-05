import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../l10n/app_localizations.dart';
import '../../model/poi_type.dart';

extension POITypeUI on POIType {
  String get spriteName => 'poi-$name';

  String displayName(AppLocalizations l10n) => switch (this) {
    POIType.cafe => l10n.poiTypeCafe,
    POIType.restaurant => l10n.poiTypeRestaurant,
    POIType.bar => l10n.poiTypeBar,
    POIType.pub => l10n.poiTypePub,
    POIType.fastFood => l10n.poiTypeFastFood,
    POIType.outdoorSeating => l10n.poiTypeOutdoorSeating,
    POIType.bench => l10n.poiTypeBench,
    POIType.picnicTable => l10n.poiTypePicnicTable,
    POIType.park => l10n.poiTypePark,
    POIType.garden => l10n.poiTypeGarden,
    POIType.pitch => l10n.poiTypeSportsPitch,
    POIType.playground => l10n.poiTypePlayground,
    POIType.fitnessStation => l10n.poiTypeFitnessStation,
    POIType.unknown => l10n.poiTypeUnknown,
  };

  IconData get icon => switch (this) {
    POIType.cafe => Symbols.local_cafe,
    POIType.restaurant => Symbols.restaurant,
    POIType.bar => Symbols.local_bar,
    POIType.pub => Symbols.sports_bar,
    POIType.fastFood => Symbols.lunch_dining,
    POIType.outdoorSeating => Symbols.deck,
    POIType.bench => Symbols.chair_alt,
    POIType.picnicTable => Symbols.table_restaurant,
    POIType.park => Symbols.nature,
    POIType.garden => Symbols.local_florist,
    POIType.pitch => Symbols.sports_baseball,
    POIType.playground => Symbols.child_hat,
    POIType.fitnessStation => Symbols.exercise,
    POIType.unknown => Symbols.location_on,
  };
}
