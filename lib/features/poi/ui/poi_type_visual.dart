import '../model/poi_type.dart';

class PoiTypeVisual {
  const PoiTypeVisual({required this.iconAssetPath, required this.iconName});

  final String iconAssetPath;
  final String iconName;
}

const Map<POIType, PoiTypeVisual> POITypeIcons = {
  POIType.cafe: PoiTypeVisual(
    iconAssetPath: 'assets/icons/cafe.png',
    iconName: 'poi-cafe',
  ),
  POIType.restaurant: PoiTypeVisual(
    iconAssetPath: 'assets/icons/restaurant.png',
    iconName: 'poi-restaurant',
  ),
  POIType.bar: PoiTypeVisual(
    iconAssetPath: 'assets/icons/bar.png',
    iconName: 'poi-bar',
  ),
  POIType.pub: PoiTypeVisual(
    iconAssetPath: 'assets/icons/pub.png',
    iconName: 'poi-pub',
  ),
  POIType.fastFood: PoiTypeVisual(
    iconAssetPath: 'assets/icons/fast_food.png',
    iconName: 'poi-fast_food',
  ),
  POIType.park: PoiTypeVisual(
    iconAssetPath: 'assets/icons/park.png',
    iconName: 'poi-park',
  ),
  POIType.bench: PoiTypeVisual(
    iconAssetPath: 'assets/icons/bench.png',
    iconName: 'poi-bench',
  ),
  POIType.playground: PoiTypeVisual(
    iconAssetPath: 'assets/icons/playground.png',
    iconName: 'poi-playground',
  ),
  POIType.pitch: PoiTypeVisual(
    iconAssetPath: 'assets/icons/pitch.png',
    iconName: 'poi-pitch',
  ),
  POIType.fitnessStation: PoiTypeVisual(
    iconAssetPath: 'assets/icons/fitness.png',
    iconName: 'poi-fitness_station',
  ),
  POIType.outdoorSeating: PoiTypeVisual(
    iconAssetPath: 'assets/icons/outdoor_seating.png',
    iconName: 'poi-outdoor_seating',
  ),
  POIType.unknown: PoiTypeVisual(
    iconAssetPath: 'assets/icons/unknown.png',
    iconName: 'poi-default',
  ),
};
