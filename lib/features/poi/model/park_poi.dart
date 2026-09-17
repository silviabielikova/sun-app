import 'package:flutter_test_project/features/poi/model/poi_type.dart';

import 'area_poi.dart';

class ParkPOI extends AreaPOI {
  const ParkPOI({
    required super.osmId,
    required super.osmType,
    required super.name,
    required super.lat,
    required super.lon,
    required super.inShade,
    super.polygon,
    this.access,
    this.surface,
  }) : super(type: POIType.park);

  final String? access;
  final String? surface;

  static ParkPOI? fromOverpassElement(Map<String, dynamic> element, {bool? inShade}) {
    final base = AreaPOI.baseFromElement(element);
    if (base == null) return null;
    return ParkPOI(
      osmId: base.osmId, osmType: base.osmType, name: base.name,
      lat: base.lat, lon: base.lon, inShade: inShade,
      polygon: base.polygon,
      access: base.tags['access'] as String?,
      surface: base.tags['surface'] as String?,
    );
  }

  @override
  ParkPOI copyWithShade(bool? shade) => ParkPOI(
    osmId: osmId, osmType: osmType, name: name,
    lat: lat, lon: lon, inShade: shade,
    polygon: polygon, access: access, surface: surface,
  );
}