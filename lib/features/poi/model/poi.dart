import 'package:flutter/foundation.dart';
import 'package:flutter_test_project/features/poi/model/poi_type.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

abstract class POI {
  const POI({
    //TODO: remove OSM dependency
    required this.osmId,
    required this.osmType,
    required this.name,
    required this.type,
    required this.inShade,
  });

  final int osmId;
  final String osmType;
  final String name;
  final POIType type;
  final bool? inShade;

  //TODO: remove maplibre dependency
  LatLng get position;

  String get id => '$osmType/$osmId';

  POI copyWithShade(bool? shade);

  static ({int osmId, String osmType, String name, Map<String, dynamic> tags})?
  baseFromElement(Map<String, dynamic> element) {
    final osmId = element['id'] as int?;
    final osmType = element['type'] as String?;
    if (osmId == null || osmType == null) {
      debugPrint('element has no id or type');
      return null;
    }
    final tags = element['tags'] as Map<String, dynamic>? ?? {};
    return (
    osmId: osmId,
    osmType: osmType,
    name: tags['name'] as String? ?? 'Unknown',
    tags: tags,
    );
  }
}