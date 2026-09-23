import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/presentation/widgets/park_poi_detail.dart';
import 'package:flutter_test_project/features/poi/presentation/widgets/restaurant_poi_detail.dart';

import '../model/area/park_poi.dart';
import '../model/poi.dart';
import '../model/poi_type.dart';
import '../model/point/restaurant_poi.dart';

Widget buildPoiDetail(POI poi) {
  return switch (poi.type) {
    POIType.restaurant => RestaurantPoiDetail(restaurant: poi as RestaurantPOI),
    POIType.park => ParkPoiDetail(park: poi as ParkPOI),
    // TODO: Handle this case.
    POIType.cafe => throw UnimplementedError(),
    // TODO: Handle this case.
    POIType.bar => throw UnimplementedError(),
    // TODO: Handle this case.
    POIType.pub => throw UnimplementedError(),
    // TODO: Handle this case.
    POIType.fastFood => throw UnimplementedError(),
    // TODO: Handle this case.
    POIType.garden => throw UnimplementedError(),
    // TODO: Handle this case.
    POIType.unknown => throw UnimplementedError(),
  };
}