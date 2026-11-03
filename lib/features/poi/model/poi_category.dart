import 'package:flutter_test_project/features/poi/model/poi_type.dart';

enum POICategory {
  foodVenues('Food Venues'),
  sport('Sport'),
  outside('Outside');

  const POICategory(this.displayName);

  final String displayName;

  List<POIType> get types => POIType.values
      .where((type) => type.category == this)
      .toList(growable: false);
}
