import 'package:flutter_test_project/features/poi/model/poi_category.dart';

enum POIType {
  cafe,
  restaurant,
  bar,
  pub,
  fastFood,
  outdoorSeating,
  bench,
  picnicTable,
  park,
  garden,
  pitch,
  playground,
  fitnessStation,
  unknown;

  POICategory? get category => switch (this) {
    cafe || restaurant || bar || pub || fastFood => POICategory.foodVenues,
    pitch || fitnessStation => POICategory.sport,
    outdoorSeating ||
    bench ||
    picnicTable ||
    park ||
    garden ||
    playground => POICategory.outside,
    unknown => null,
  };
}
