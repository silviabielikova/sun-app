import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/presentation/widgets/park_poi_detail.dart';
import 'package:flutter_test_project/features/poi/presentation/widgets/restaurant_poi_detail.dart';

import '../model/area/park_poi.dart';
import '../model/poi_with_status.dart';
import '../model/point/restaurant_poi.dart';

Widget buildPoiDetail(
  PoiWithStatus item, {
  required VoidCallback onFavouritePressed,
}) {
  return switch (item.poi) {
    RestaurantPOI poi => RestaurantPoiDetail(
      restaurant: poi,
      isFavourite: item.isFavourite,
      onFavouritePressed: onFavouritePressed,
    ),
    ParkPOI poi => ParkPoiDetail(
      park: poi,
      isFavourite: item.isFavourite,
      onFavouritePressed: onFavouritePressed,
    ),
    // TODO: other types
    _ => throw UnimplementedError(),
  };
}
