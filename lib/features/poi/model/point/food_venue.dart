import 'package:flutter_test_project/features/poi/model/opening_hours.dart';

import '../../../../types/lat_lon.dart';
import '../area/outdoor_seating_poi.dart';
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
    this.outdoorSeating,
    this.estimatedOutdoorSeatingPosition,
  });

  final String? cuisine;
  final OpeningHours? openingHours;
  final bool? hasOutdoorSeating;
  final String? website;
  final OutdoorSeatingPOI? outdoorSeating;
  final LatLon? estimatedOutdoorSeatingPosition;

  @override
  LatLon get anchorPosition =>
      estimatedOutdoorSeatingPosition ?? position;


  FoodVenuePOI copyWith({
    String? id,
    String? name,
    LatLon? position,
    String? cuisine,
    OpeningHours? openingHours,
    bool? hasOutdoorSeating,
    String? website,
    OutdoorSeatingPOI? outdoorSeating,
    LatLon? estimatedOutdoorSeatingPosition,
  }) {
    return FoodVenuePOI(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type,
      position: position ?? this.position,
      cuisine: cuisine ?? this.cuisine,
      openingHours: openingHours ?? this.openingHours,
      hasOutdoorSeating: hasOutdoorSeating ?? this.hasOutdoorSeating,
      website: website ?? this.website,
      outdoorSeating: outdoorSeating ?? this.outdoorSeating,
      estimatedOutdoorSeatingPosition:
          estimatedOutdoorSeatingPosition ?? this.estimatedOutdoorSeatingPosition,
    );
  }

  @override
  String toString() {
    return 'FoodVenuePOI{cuisine: $cuisine, openingHours: $openingHours, hasOutdoorSeating: $hasOutdoorSeating, website: $website, outdoorSeatingPosition: $estimatedOutdoorSeatingPosition}';
  }
}
