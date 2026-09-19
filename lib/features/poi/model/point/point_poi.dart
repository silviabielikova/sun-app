import 'package:flutter_test_project/features/poi/model/poi.dart';

import '../../../../types/lat_lon.dart';

abstract class PointPOI extends POI {
  const PointPOI({
    required super.id,
    required super.name,
    required super.type,
    required super.inShade,
    required this.coords,
  });

  final LatLon coords;

  @override
  LatLon get position => coords;
}
