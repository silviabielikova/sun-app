import '../../model/poi_type.dart';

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
}