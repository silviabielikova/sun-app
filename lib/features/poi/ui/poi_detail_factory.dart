import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/model/point/food_venue.dart';
import 'package:flutter_test_project/features/poi/ui/widgets/food_venue_detail.dart';
import 'package:flutter_test_project/features/poi/ui/widgets/park_poi_detail.dart';
import 'package:flutter_test_project/features/poi/ui/widgets/poi_detail.dart';
import '../../poi_with_status/model/poi_with_status.dart';
import '../model/area/park_poi.dart';
import '../model/poi.dart';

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
