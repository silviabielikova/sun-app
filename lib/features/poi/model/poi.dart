import 'package:flutter_test_project/features/poi/model/poi_type.dart';

class POI {
  final String name;
  final POIType type;
  final double lat;
  final double lon;
  final bool? inShade;

  const POI({
    required this.name,
    required this.type,
    required this.lat,
    required this.lon,
    required this.inShade,
  });

  /// Parses a single element from an Overpass [out:json] response.
  /// Returns null if the element has no usable coordinates.
  static POI? fromOverpassElement(Map<String, dynamic> element, {bool? inShade}) {
    final lat = (element['lat'] ?? element['center']?['lat'])?.toDouble();
    final lon = (element['lon'] ?? element['center']?['lon'])?.toDouble();
    if (lat == null || lon == null) return null;

    final tags = element['tags'] as Map<String, dynamic>? ?? {};
    final rawType = (tags['amenity'] ?? tags['leisure'] ?? '') as String;

    return POI(
      name: tags['name'] as String? ?? 'Unknown',
      type: POIType.fromOsmTag(rawType),
      lat: lat,
      lon: lon,
      inShade: inShade,
    );
  }

  POI copyWithShade(bool? shade) {
    return POI(name: name, type: type, lat: lat, lon: lon, inShade: shade);
  }
}