import 'package:flutter_test_project/features/poi/model/poi.dart';

import '../../../../types/lat_lon.dart';

abstract class AreaPOI extends POI {
  const AreaPOI({
    required super.id,
    required super.name,
    required super.type,
    required this.center,
    this.polygon,
  });

  final LatLon center;
  final List<LatLon>? polygon;

  @override
  LatLon get position => center;

  @override
  String toString() {
    return 'AreaPOI{center: $center, polygon: $polygon}';
  }
}
