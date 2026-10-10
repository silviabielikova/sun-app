import 'package:flutter/foundation.dart';
import 'package:flutter_test_project/features/poi/data/osm/overpass_service.dart';

import '../../../../types/lat_lon.dart';
import '../../../../types/result.dart';
import '../../model/area/park_poi.dart';
import '../../model/poi.dart';
import '../../model/poi_type.dart';
import '../../model/point/bar_poi.dart';
import '../../model/point/cafe_poi.dart';
import '../../model/point/restaurant_poi.dart';
import '../poi_repository.dart';

class OverpassPoiRepository implements PoiRepository {
  OverpassPoiRepository({required OverpassService service})
    : _service = service;

  final OverpassService _service;

  static const _osmFilters = {
    POIType.restaurant: ('amenity', 'restaurant'),
    POIType.cafe: ('amenity', 'cafe'),
    POIType.park: ('leisure', 'park'),
    POIType.bar: ('amenity', 'bar'),
  };

  @override
  Future<Result<List<POI>>> getPoisInBounds({
    required double south,
    required double west,
    required double north,
    required double east,
    Set<POIType> types = const {
      POIType.restaurant,
      POIType.cafe,
      POIType.park,
    },
  }) async {
    final boundingBox = '$south,$west,$north,$east';
    final filters = [for (final t in types) _osmFilters[t]!];

    final statements = [
      for (final (key, value) in filters) ...[
        'node["$key"="$value"]($boundingBox);',
        'way["$key"="$value"]($boundingBox);',
      ],
    ].join();
    final query = '[out:json][timeout:25];($statements);out tags center geom qt;';

    final result = await _service.execute(query);

    return switch (result) {
      Ok(:final value) => Result<List<POI>>.ok(
        value.map(_buildPoi).whereType<POI>().toList(),
      ),
      Error(:final error) => Result<List<POI>>.error(error),
    };
  }

  POI? _buildPoi(Map<String, dynamic> element) {
    final tags = element['tags'] as Map<String, dynamic>? ?? {};
    final tag = (tags['amenity'] ?? tags['leisure']) as String?;

    return switch (tag) {
      'restaurant' => _buildRestaurant(element, tags),
      'park' => _buildPark(element, tags),
      'cafe' => _buildCafe(element, tags),
      'bar' => _buildBar(element, tags),
      _ => null,
    };
  }

  RestaurantPOI? _buildRestaurant(
    Map<String, dynamic> element,
    Map<String, dynamic> tags,
  ) {
    final id = _idOf(element);
    final position = _position(element);
    if (id == null || position == null) return null;

    return RestaurantPOI(
      id: id,
      name: _nameOf(tags),
      coords: position,
      inShade: null,
      cuisine: tags['cuisine'] as String?,
      openingHours: tags['opening_hours'] as String?,
      hasOutdoorSeating: tags['outdoor_seating'] == 'yes',
      website: tags['website'] as String?,
    );
  }

  CafePOI? _buildCafe(Map<String, dynamic> element, Map<String, dynamic> tags) {
    final id = _idOf(element);
    final position = _position(element);
    if (id == null || position == null) return null;

    return CafePOI(
      id: id,
      name: _nameOf(tags),
      coords: position,
      inShade: null,
      openingHours: tags['opening_hours'] as String?,
      hasOutdoorSeating: tags['outdoor_seating'] == 'yes',
      website: tags['website'] as String?,
    );
  }

  BarPOI? _buildBar(Map<String, dynamic> element, Map<String, dynamic> tags) {
    final id = _idOf(element);
    final position = _position(element);
    if (id == null || position == null) return null;

    return BarPOI(
      id: id,
      name: _nameOf(tags),
      coords: position,
      inShade: null,
      openingHours: tags['opening_hours'] as String?,
      hasOutdoorSeating: tags['outdoor_seating'] == 'yes',
      website: tags['website'] as String?,
    );
  }

  ParkPOI? _buildPark(Map<String, dynamic> element, Map<String, dynamic> tags) {
    final id = _idOf(element);
    final position = _position(element);
    if (id == null || position == null) return null;

    return ParkPOI(
      id: id,
      name: _nameOf(tags),
      center: position,
      inShade: null,
      polygon: _closedRing(element['geometry']),
      access: tags['access'] as String?,
      surface: tags['surface'] as String?,
    );
  }

  String? _idOf(Map<String, dynamic> element) {
    final osmId = element['id'] as int?;
    final osmType = element['type'] as String?;
    if (osmId == null || osmType == null) {
      debugPrint('element has no id or type');
      return null;
    }
    return '$osmType/$osmId';
  }

  String _nameOf(Map<String, dynamic> tags) =>
      tags['name'] as String? ?? 'Unknown';

  /// lat/lon (nodes), else `center`, else the bounds midpoint (ways fetched with `geom`).
  LatLon? _position(Map<String, dynamic> e) {
    final lat = e['lat'];
    final lon = e['lon'];
    if (lat is num && lon is num) {
      return LatLon(lat.toDouble(), lon.toDouble());
    }
    final center = e['center'];
    if (center is Map && center['lat'] is num && center['lon'] is num) {
      return LatLon(
        (center['lat'] as num).toDouble(),
        (center['lon'] as num).toDouble(),
      );
    }
    final bounds = e['bounds'];
    if (bounds is Map &&
        bounds['minlat'] is num &&
        bounds['maxlat'] is num &&
        bounds['minlon'] is num &&
        bounds['maxlon'] is num) {
      return LatLon(
        ((bounds['minlat'] as num) + (bounds['maxlat'] as num)) / 2,
        ((bounds['minlon'] as num) + (bounds['maxlon'] as num)) / 2,
      );
    }
    debugPrint('${e['type']}/${e['id']} has no lat/lon/center/bounds');
    return null;
  }

  List<LatLon>? _closedRing(dynamic geom) {
    if (geom is! List || geom.length < 4) return null;
    final pts = geom
        .map(
          (n) => LatLon(
            (n['lat'] as num).toDouble(),
            (n['lon'] as num).toDouble(),
          ),
        )
        .toList();
    final closed =
        pts.first.latitude == pts.last.latitude &&
        pts.first.longitude == pts.last.longitude;
    return closed ? pts : null;
  }
}
