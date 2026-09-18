import 'package:flutter_test_project/features/poi/model/poi_type.dart';
import 'package:flutter_test_project/features/poi/model/point/point_poi.dart';

class RestaurantPOI extends PointPOI {
  const RestaurantPOI({
    required super.osmId,
    required super.osmType,
    required super.name,
    required super.lat,
    required super.lon,
    required super.inShade,
    this.cuisine,
    this.openingHours,
    this.hasOutdoorSeating,
    this.website,
  }) : super(type: POIType.restaurant);

  final String? cuisine;
  final String? openingHours;
  final bool? hasOutdoorSeating;
  final String? website;

  static RestaurantPOI? fromOverpassElement(Map<String, dynamic> element, {bool? inShade}) {
    final base = PointPOI.baseFromElement(element);
    if (base == null) return null;
    return RestaurantPOI(
      osmId: base.osmId,
      osmType: base.osmType,
      name: base.name,
      lat: base.lat,
      lon: base.lon,
      inShade: inShade,
      cuisine: base.tags['cuisine'] as String?,
      openingHours: base.tags['opening_hours'] as String?,
      hasOutdoorSeating: base.tags['outdoor_seating'] == 'yes',
      website: base.tags['website'] as String?,
    );
  }

  @override
  RestaurantPOI copyWithShade(bool? shade) => RestaurantPOI(
    osmId: osmId, osmType: osmType, name: name,
    lat: lat, lon: lon, inShade: shade,
    cuisine: cuisine, openingHours: openingHours,
    hasOutdoorSeating: hasOutdoorSeating, website: website,
  );
}