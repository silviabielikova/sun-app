import 'package:flutter/foundation.dart';
import 'package:flutter_test_project/features/poi/data/osm/osm_constants.dart';
import 'package:flutter_test_project/features/poi/model/area/sport_poi.dart';

import '../../../../types/lat_lon.dart';
import '../../model/area/outdoor_seating_poi.dart';
import '../../model/area/park_poi.dart';
import '../../model/area/playground_poi.dart';
import '../../model/opening_hours.dart';
import '../../model/poi.dart';
import '../../model/poi_type.dart';
import '../../model/point/bench_poi.dart';
import '../../model/point/food_venue.dart';
import 'osm_opening_hours_parser.dart';

class PoiFromOverpassBuilder {
  const PoiFromOverpassBuilder();

  List<POI> buildAll(List<Map<String, dynamic>> elements) {
    final pois = <POI>[];
    for (final element in elements) {
      final poi = buildPoi(element);
      if (poi != null) {
        pois.add(poi);
      }
    }
    return pois;
  }

  POI? buildPoi(Map<String, dynamic> element) {
    final id = _idOf(element);
    final position = _position(element);
    if (id == null || position == null) return null;

    final tags = element[OsmKey.tags] as Map<String, dynamic>? ?? {};

    final type = _typeOf(tags);
    if (type == null) return null;

    return switch (type) {
      POIType.restaurant ||
      POIType.cafe ||
      POIType.bar ||
      POIType.pub ||
      POIType.fastFood => FoodVenuePOI(
        id: id,
        name: _nameOf(tags),
        type: type,
        position: position,
        cuisine: tags[OsmKey.cuisine] as String?,
        openingHours: _openingHours(tags),
        hasOutdoorSeating: _hasOutdoorSeating(tags),
        website: _website(tags),
      ),
      POIType.fitnessStation || POIType.pitch => SportPOI(
        id: id,
        name: _nameOf(tags),
        type: type,
        position: position,
        sport: tags[OsmKey.sport] as String?,
      ),
      POIType.park => ParkPOI(
        id: id,
        name: _nameOf(tags),
        position: position,
        polygon: _closedRing(element[OsmKey.geometry]),
        access: tags[OsmKey.access] as String?,
        surface: tags[OsmKey.surface] as String?,
      ),
      POIType.outdoorSeating => OutdoorSeatingPOI(
        id: id,
        name: _nameOf(tags),
        position: position,
        polygon: _closedRing(element[OsmKey.geometry]),
        access: tags[OsmKey.access] as String?,
      ),
      POIType.playground => PlaygroundPOI(
        id: id,
        name: _nameOf(tags),
        position: position,
        polygon: _closedRing(element[OsmKey.geometry]),
        access: tags[OsmKey.access] as String?,
        surface: tags[OsmKey.surface] as String?,
      ),
      POIType.bench => BenchPOI(
        id: id,
        name: _nameOf(tags),
        type: type,
        position: position,
      ),
      _ => null,
    };
  }

  POIType? _typeOf(Map<String, dynamic> tags) {
    return switch (tags[OsmKey.amenity]) {
      OsmValue.restaurant => POIType.restaurant,
      OsmValue.cafe => POIType.cafe,
      OsmValue.pub => POIType.pub,
      OsmValue.bar => POIType.bar,
      OsmValue.fastFood => POIType.fastFood,
      OsmValue.bench => POIType.bench,
      _ => switch (tags[OsmKey.leisure]) {
        OsmValue.park => POIType.park,
        OsmValue.playground => POIType.playground,
        OsmValue.pitch => POIType.pitch,
        OsmValue.fitnessStation => POIType.fitnessStation,
        OsmValue.outdoorSeating => POIType.outdoorSeating,
        _ => null,
      },
    };
  }

  String? _idOf(Map<String, dynamic> element) {
    final osmId = element[OsmKey.id] as int?;
    final osmType = element[OsmKey.type] as String?;
    if (osmId == null || osmType == null) {
      debugPrint('element has no id or type');
      return null;
    }
    return '$osmType/$osmId';
  }

  String? _nameOf(Map<String, dynamic> tags) =>
      tags[OsmKey.name] as String?;

  /// lat/lon (nodes), else `center`, else the bounds midpoint (ways fetched with `geom`).
  LatLon? _position(Map<String, dynamic> e) {
    final lat = e[OsmKey.lat];
    final lon = e[OsmKey.lon];
    if (lat is num && lon is num) {
      return LatLon(lat.toDouble(), lon.toDouble());
    }
    final center = e[OsmKey.center];
    if (center is Map &&
        center[OsmKey.lat] is num &&
        center[OsmKey.lon] is num) {
      return LatLon(
        (center[OsmKey.lat] as num).toDouble(),
        (center[OsmKey.lon] as num).toDouble(),
      );
    }
    final bounds = e[OsmKey.bounds];
    if (bounds is Map &&
        bounds[OsmKey.minLat] is num &&
        bounds[OsmKey.maxLat] is num &&
        bounds[OsmKey.minLon] is num &&
        bounds[OsmKey.maxLon] is num) {
      return LatLon(
        ((bounds[OsmKey.minLat] as num) + (bounds[OsmKey.maxLat] as num)) / 2,
        ((bounds[OsmKey.minLon] as num) + (bounds[OsmKey.maxLon] as num)) / 2,
      );
    }
    debugPrint(
      '${e[OsmKey.type]}/${e[OsmKey.id]} has no lat/lon/center/bounds',
    );
    return null;
  }

  List<LatLon>? _closedRing(dynamic geom) {
    if (geom is! List || geom.length < 4) return null;
    final pts = geom
        .map(
          (n) => LatLon(
            (n[OsmKey.lat] as num).toDouble(),
            (n[OsmKey.lon] as num).toDouble(),
          ),
        )
        .toList();
    final closed =
        pts.first.latitude == pts.last.latitude &&
        pts.first.longitude == pts.last.longitude;
    return closed ? pts : null;
  }

  OpeningHours? _openingHours(Map<String, dynamic> tags) {
    String? rawOpeningHours = tags[OsmKey.openingHours];

    OpeningHours? openingHours;
    if (rawOpeningHours != null) {
      const parser = OsmOpeningHoursParser();
      openingHours = parser.tryParse(tags[OsmKey.openingHours]);
    }

    return openingHours;
  }

  bool _hasOutdoorSeating(Map<String, dynamic> tags) {
    final value = tags[OsmKey.outdoorSeating];
    return value is String &&
        OsmValue.outdoorSeatingValues.contains(value.trim().toLowerCase());
  }

  String? _website(Map<String, dynamic> tags) {
    return tags[OsmKey.website] as String?;
  }
}
