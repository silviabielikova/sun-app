import 'package:flutter/foundation.dart';
import 'package:flutter_test_project/features/poi/data/osm/overpass_service.dart';

import '../../../../types/lat_lon.dart';
import '../../../../types/result.dart';
import '../../model/area/park_poi.dart';
import '../../model/poi.dart';
import '../../model/point/restaurant_poi.dart';
import '../poi_repository.dart';

class OverpassPoiRepository implements PoiRepository {
  OverpassPoiRepository({required OverpassService service})
    : _service = service;

  final OverpassService _service;

  @override
  Future<Result<List<POI>>> getPoisInBounds({
    required double south,
    required double west,
    required double north,
    required double east,
  }) async {
    final result = await _service.fetchElements(
      south: south,
      west: west,
      north: north,
      east: east,
    );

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
