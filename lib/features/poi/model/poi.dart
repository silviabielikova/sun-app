import 'package:flutter_test_project/features/poi/model/poi_type.dart';

import '../../../types/lat_lon.dart';

abstract class POI {
  const POI({
    required this.id,
    required this.name,
    required this.type,
    required this.inShade,
  });

  final String id;
  final String name;
  final POIType type;
  final bool? inShade;

  LatLon get position;

  POI copyWithShade(bool? shade);
}
