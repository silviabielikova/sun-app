import 'package:flutter_test_project/features/poi/model/poi_type.dart';
import 'package:flutter_test_project/features/poi/model/point/point_poi.dart';

class RestaurantPOI extends PointPOI {
  const RestaurantPOI({
    required super.id,
    required super.name,
    required super.coords,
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

  @override
  RestaurantPOI copyWithShade(bool? shade) => RestaurantPOI(
    id: id,
    name: name,
    coords: coords,
    inShade: shade,
    cuisine: cuisine,
    openingHours: openingHours,
    hasOutdoorSeating: hasOutdoorSeating,
    website: website,
  );
}
