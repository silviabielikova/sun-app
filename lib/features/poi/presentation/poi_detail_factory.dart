import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/model/point/food_venue.dart';
import 'package:flutter_test_project/features/poi/presentation/widgets/park_poi_detail.dart';
import 'package:flutter_test_project/features/poi/presentation/widgets/food_venue_detail.dart';
import 'package:flutter_test_project/features/poi/presentation/widgets/poi_detail.dart';

import '../model/area/park_poi.dart';
import '../model/poi.dart';
import '../../poiWithStatus/model/poi_with_status.dart';

Widget buildPoiDetail(
  PoiWithStatus item, {
  required VoidCallback onFavouritePressed,
}) {
  return switch (item.poi) {
    FoodVenuePOI poi => FoodVenueDetail(
      poi: poi,
      isFavourite: item.isFavourite,
      onFavouritePressed: onFavouritePressed,
    ),
    ParkPOI poi => ParkPoiDetail(
      park: poi,
      isFavourite: item.isFavourite,
      onFavouritePressed: onFavouritePressed,
    ),
    // TODO: other types
    POI poi => PoiDetail(
      name: poi.name,
      isFavourite: item.isFavourite,
      onFavouritePressed: onFavouritePressed,
      attributes: [],
      type: poi.type,
    ),
  };
}
