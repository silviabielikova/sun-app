import 'package:flutter_test_project/features/poi/model/poi_type.dart';

abstract class POI {
  const POI({
    required this.osmId,
    required this.osmType,
    required this.name,
    required this.type,
    required this.lat,
    required this.lon,
    required this.inShade,
  });

  final int osmId;
  final String osmType;
  final String name;
  final POIType type;
  final double lat; // always the point or centroid
  final double lon;
  final bool? inShade;

  String get id => '$osmType/$osmId';

  POI copyWithShade(bool? shade);

  static ({int osmId, String osmType, String name, double lat, double lon, Map<String, dynamic> tags})?
  baseFromElement(Map<String, dynamic> element) {
    final osmId = element['id'] as int?;
    final osmType = element['type'] as String?;
    if (osmId == null || osmType == null) return null;

    final lat = (element['lat'] ?? element['center']?['lat'])?.toDouble();
    final lon = (element['lon'] ?? element['center']?['lon'])?.toDouble();
    if (lat == null || lon == null) return null;

    final tags = element['tags'] as Map<String, dynamic>? ?? {};
    final name = tags['name'] as String? ?? 'Unknown';

    return (osmId: osmId, osmType: osmType, name: name, lat: lat, lon: lon, tags: tags);
  }
}