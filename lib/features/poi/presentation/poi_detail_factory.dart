import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/presentation/widgets/park_poi_detail.dart';
import 'package:flutter_test_project/features/poi/presentation/widgets/restaurant_poi_detail.dart';

import '../model/area/park_poi.dart';
import '../model/poi.dart';
import '../model/point/restaurant_poi.dart';

Widget buildPoiDetail(
  POI poi, {
  required bool isFavourite,
  required VoidCallback onFavouritePressed,
}) {
  return switch (poi) {
    RestaurantPOI() => RestaurantPoiDetail(
      restaurant: poi,
      isFavourite: isFavourite,
      onFavouritePressed: onFavouritePressed,
    ),
    ParkPOI() => ParkPoiDetail(
      park: poi,
      isFavourite: isFavourite,
      onFavouritePressed: onFavouritePressed,
    ),
    // TODO: Handle this case.
    POI() => throw UnimplementedError(),
  };
}
