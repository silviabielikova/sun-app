import 'package:flutter/foundation.dart';
import 'package:flutter_test_project/features/poi/model/poi.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

abstract class PointPOI extends POI {
  const PointPOI({
    required super.osmId,
    required super.osmType,
    required super.name,
    required super.type,
    required super.inShade,
    required this.lat,
    required this.lon,
  });

  final double lat;
  final double lon;

  @override
  LatLng get position => LatLng(lat, lon);

  static ({int osmId, String osmType, String name, double lat, double lon, Map<String, dynamic> tags})?
  baseFromElement(Map<String, dynamic> element) {
    final base = POI.baseFromElement(element);
    if (base == null) return null;

    final lat = (element['lat'] ?? element['center']?['lat']) as num?;
    final lon = (element['lon'] ?? element['center']?['lon']) as num?;
    if (lat == null || lon == null) {
      debugPrint('${base.osmType}/${base.osmId} has no lat/lon/center');
      return null;
    }
    return (
    osmId: base.osmId, osmType: base.osmType, name: base.name,
    tags: base.tags, lat: lat.toDouble(), lon: lon.toDouble(),
    );
  }
}