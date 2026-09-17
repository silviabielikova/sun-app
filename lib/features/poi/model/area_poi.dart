import 'package:flutter_test_project/features/poi/model/poi.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

abstract class AreaPOI extends POI {
  const AreaPOI({
    required super.osmId,
    required super.osmType,
    required super.name,
    required super.type,
    required super.lat,
    required super.lon,
    required super.inShade,
    this.polygon,
  });

  final List<LatLng>? polygon;

  static ({int osmId, String osmType, String name, double lat, double lon, List<LatLng>? polygon, Map<String, dynamic> tags})?
  baseFromElement(Map<String, dynamic> element) {
    final base = POI.baseFromElement(element);
    if (base == null) return null;

    List<LatLng>? polygon;
    if (element['geometry'] != null) {
      polygon = (element['geometry'] as List).map((n) => LatLng(
        (n['lat'] as num).toDouble(),
        (n['lon'] as num).toDouble(),
      )).toList();
    }

    return (osmId: base.osmId, osmType: base.osmType, name: base.name,
    lat: base.lat, lon: base.lon, tags: base.tags, polygon: polygon);
  }
}