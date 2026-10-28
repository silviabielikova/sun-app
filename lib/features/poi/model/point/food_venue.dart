import 'package:flutter_test_project/features/poi/model/opening_hours.dart';
import 'package:flutter_test_project/features/poi/model/point/point_poi.dart';

class FoodVenuePOI extends PointPOI {
  const FoodVenuePOI({
    required super.id,
    required super.name,
    required super.type,
    required super.coords,
    this.cuisine,
    this.openingHours,
    this.hasOutdoorSeating,
    this.website,
  });

  final String? cuisine;
  final OpeningHours? openingHours;
  final bool? hasOutdoorSeating;
  final String? website;

  @override
  String toString() {
    return 'FoodVenuePOI{cuisine: $cuisine, openingHours: $openingHours, hasOutdoorSeating: $hasOutdoorSeating, website: $website}';
  }
}
