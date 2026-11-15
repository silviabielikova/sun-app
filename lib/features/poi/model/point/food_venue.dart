import 'package:flutter_test_project/features/poi/model/opening_hours.dart';

import '../poi.dart';

class FoodVenuePOI extends POI {
  const FoodVenuePOI({
    required super.id,
    required super.name,
    required super.type,
    required super.position,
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
