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
    iconAssetPath: 'assets/icons/bar.png',
    iconName: 'poi-pub',
  ),
  POIType.fastFood: PoiTypeVisual(
    iconAssetPath: 'assets/icons/restaurant.png',
    iconName: 'poi-fast_food',
  ),
  POIType.park: PoiTypeVisual(
    iconAssetPath: 'assets/icons/park.png',
    iconName: 'poi-park',
  ),
  POIType.garden: PoiTypeVisual(
    iconAssetPath: 'assets/icons/park.png',
    iconName: 'poi-garden',
  ),
  POIType.unknown: PoiTypeVisual(
    iconAssetPath: 'assets/icons/cafe.png',
    iconName: 'poi-default',
  ),
};
