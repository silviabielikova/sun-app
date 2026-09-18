import 'package:flutter/foundation.dart';
import 'package:flutter_test_project/features/poi/model/poi.dart';

import '../../../../types/lat_lon.dart';

abstract class AreaPOI extends POI {
  const AreaPOI({
    required super.osmId,
    required super.osmType,
    required super.name,
    required super.type,
    required super.inShade,
    required this.center,
    this.polygon,
  });

  final LatLon center;
  final List<LatLon>? polygon;

  @override
  LatLon get position => center;

  static ({int osmId, String osmType, String name, LatLon center, List<LatLon>? polygon, Map<String, dynamic> tags})?
  baseFromElement(Map<String, dynamic> element) {
    final base = POI.baseFromElement(element);
    if (base == null) return null;

    final center = _center(element);
    if (center == null) {
      debugPrint('${base.osmType}/${base.osmId} has no center or bounds');
      return null;
    }
    return (
    osmId: base.osmId, osmType: base.osmType, name: base.name,
    tags: base.tags, center: center, polygon: _closedRing(element['geometry']),
    );
  }

  static LatLon? _center(Map<String, dynamic> e) {
    final center = e['center'];
    if (center is Map && center['lat'] is num && center['lon'] is num) {
      return LatLon((center['lat'] as num).toDouble(), (center['lon'] as num).toDouble());
    }
    final bounds = e['bounds'];
    if (bounds is Map &&
        bounds['minlat'] is num && bounds['maxlat'] is num &&
        bounds['minlon'] is num && bounds['maxlon'] is num) {
      return LatLon(
        ((bounds['minlat'] as num) + (bounds['maxlat'] as num)) / 2,
        ((bounds['minlon'] as num) + (bounds['maxlon'] as num)) / 2,
      );
    }
    return null;
  }

  static List<LatLon>? _closedRing(dynamic geom) {
    if (geom is! List || geom.length < 4) return null;
    final pts = geom
        .map((n) => LatLon((n['lat'] as num).toDouble(), (n['lon'] as num).toDouble()))
        .toList();
    final closed = pts.first.latitude == pts.last.latitude &&
        pts.first.longitude == pts.last.longitude;
    return closed ? pts : null;
  }
}