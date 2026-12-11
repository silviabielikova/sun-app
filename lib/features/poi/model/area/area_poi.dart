import 'package:sun_app/features/poi/model/poi.dart';

import '../../../../types/lat_lon.dart';

abstract class AreaPOI extends POI {
  const AreaPOI({
    required super.id,
    required super.name,
    required super.type,
    required super.position,
    this.polygon,
  });

  final List<LatLon>? polygon;

  @override
  String toString() {
    return 'AreaPOI{polygon: $polygon}';
  }
}
