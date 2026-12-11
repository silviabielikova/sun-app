import 'package:flutter_test_project/features/poi/model/poi_type.dart';

import '../../../types/lat_lon.dart';

abstract class POI {
  const POI({
    required this.id,
    required this.name,
    required this.type,
    required this.position
  });

  final String id;
  final String? name;
  final POIType type;
  final LatLon position;

  LatLon get anchorPosition => position;

  @override
  String toString() {
    return 'POI{id: $id, name: $name, type: $type}';
  }
}
