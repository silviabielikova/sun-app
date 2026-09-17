import 'package:flutter_test_project/features/poi/model/poi.dart';

abstract class PointPOI extends POI {
  const PointPOI({
    required super.osmId,
    required super.osmType,
    required super.name,
    required super.type,
    required super.lat,
    required super.lon,
    required super.inShade,
  });

  static ({int osmId, String osmType, String name, double lat, double lon, Map<String, dynamic> tags})?
  baseFromElement(Map<String, dynamic> element) {
    return POI.baseFromElement(element);
  }
}