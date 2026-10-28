import 'package:flutter_test_project/features/poi/model/opening_hours.dart';
import 'package:flutter_test_project/features/poi/model/poi_type.dart';
import 'package:flutter_test_project/features/poi/model/point/point_poi.dart';

class RestaurantPOI extends PointPOI {
  const RestaurantPOI({
    required super.id,
    required super.name,
    required super.coords,
    this.cuisine,
    this.openingHours,
    this.hasOutdoorSeating,
    this.website,
  }) : super(type: POIType.restaurant);

  final String? cuisine;
  final OpeningHours? openingHours;
  final bool? hasOutdoorSeating;
  final String? website;
}
