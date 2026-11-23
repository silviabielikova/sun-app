import '../../../../l10n/app_localizations.dart';
import '../../model/poi_type.dart';

class PoiTypeVisual {
  const PoiTypeVisual({required this.iconAssetPath, required this.iconName});

  final String iconAssetPath;
  final String iconName;
}

extension POITypeUI on POIType {
  String displayName(AppLocalizations l10n) {
    switch (this) {
      case POIType.cafe: return l10n.poiTypeCafe;
      case POIType.restaurant: return l10n.poiTypeRestaurant;
      case POIType.bar: return l10n.poiTypeBar;
      case POIType.pub: return l10n.poiTypePub;
      case POIType.fastFood: return l10n.poiTypeFastFood;
      case POIType.outdoorSeating: return l10n.poiTypeOutdoorSeating;
      case POIType.bench: return l10n.poiTypeBench;
      case POIType.picnicTable: return l10n.poiTypePicnicTable;
      case POIType.park: return l10n.poiTypePark;
      case POIType.garden: return l10n.poiTypeGarden;
      case POIType.pitch: return l10n.poiTypeSportsPitch;
      case POIType.playground: return l10n.poiTypePlayground;
      case POIType.fitnessStation: return l10n.poiTypeFitnessStation;
      case POIType.unknown: return l10n.poiTypeUnknown;
    }
  }

  PoiTypeVisual get icon => switch (this) {
    POIType.cafe => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/cafe.png',
      iconName: 'poi-cafe',
    ),
    POIType.restaurant => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/restaurant.png',
      iconName: 'poi-restaurant',
    ),
    POIType.bar => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/bar.png',
      iconName: 'poi-bar',
    ),
    POIType.pub => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/pub.png',
      iconName: 'poi-pub',
    ),
    POIType.fastFood => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/fast_food.png',
      iconName: 'poi-fast_food',
    ),
    POIType.outdoorSeating => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/outdoor_seating.png',
      iconName: 'poi-outdoor_seating',
    ),
    POIType.bench => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/bench.png',
      iconName: 'poi-bench',
    ),
    POIType.picnicTable => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/bench.png', //TODO
      iconName: 'poi-picnic_table',
    ),
    POIType.park => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/park.png',
      iconName: 'poi-park',
    ),
    POIType.garden => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/park.png', //TODO
      iconName: 'poi-garden',
    ),
    POIType.pitch => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/pitch.png',
      iconName: 'poi-pitch',
    ),
    POIType.playground => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/playground.png',
      iconName: 'poi-playground',
    ),
    POIType.fitnessStation => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/fitness.png',
      iconName: 'poi-fitness_station',
    ),
    POIType.unknown => const PoiTypeVisual(
      iconAssetPath: 'assets/icons/unknown.png',
      iconName: 'poi-default',
    ),
  };
}