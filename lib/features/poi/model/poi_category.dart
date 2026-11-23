import 'package:flutter_test_project/features/poi/model/poi_type.dart';

enum POICategory {
  foodVenues,
  sport,
  outside;

  List<POIType> get types => POIType.values
      .where((type) => type.category == this)
      .toList(growable: false);
}
