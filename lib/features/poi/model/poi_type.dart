enum POIType {
  cafe,
  restaurant,
  bar,
  pub,
  fastFood,
  park,
  garden,
  unknown;

  static POIType fromOsmTag(String tag) {
    switch (tag) {
      case 'cafe':
        return POIType.cafe;
      case 'restaurant':
        return POIType.restaurant;
      case 'bar':
        return POIType.bar;
      case 'pub':
        return POIType.pub;
      case 'fast_food':
        return POIType.fastFood;
      case 'park':
        return POIType.park;
      case 'garden':
        return POIType.garden;
      default:
        return POIType.unknown;
    }
  }
}
