import '../../model/poi_type.dart';

class PoiTypeVisual {
  const PoiTypeVisual({required this.iconAssetPath, required this.iconName});

  final String iconAssetPath;
  final String iconName;
}

extension POITypeUI on POIType {
  String get displayName {
    switch (this) {
      case POIType.cafe: return 'Café';
      case POIType.restaurant: return 'Restaurant';
      case POIType.bar: return 'Bar';
      case POIType.pub: return 'Pub';
      case POIType.fastFood: return 'Fast Food';
      case POIType.outdoorSeating: return 'Outdoor Seating';
      case POIType.bench: return 'Bench';
      case POIType.picnicTable: return 'Picnic Table';
      case POIType.park: return 'Park';
      case POIType.garden: return 'Garden';
      case POIType.pitch: return 'Sports Pitch';
      case POIType.playground: return 'Playground';
      case POIType.fitnessStation: return 'Fitness Station';
      case POIType.unknown: return 'Unknown Area';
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