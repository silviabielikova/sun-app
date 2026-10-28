import 'package:flutter/foundation.dart';

import '../../../../types/lat_lon.dart';
import '../../model/area/park_poi.dart';
import '../../model/opening_hours.dart';
import '../../model/poi.dart';
import '../../model/point/bar_poi.dart';
import '../../model/point/cafe_poi.dart';
import '../../model/point/restaurant_poi.dart';
import 'osm_opening_hours_parser.dart';

class PoiFromOverpassBuilder {
  const PoiFromOverpassBuilder();

  POI? buildPoi(Map<String, dynamic> element) {
    final id = _idOf(element);
    final position = _position(element);
    if (id == null || position == null) return null;

    final tags = element['tags'] as Map<String, dynamic>? ?? {};
    final type = (tags['amenity'] ?? tags['leisure']) as String?;

    return switch (type) {
      'restaurant' => RestaurantPOI(
        id: id,
        name: _nameOf(tags),
        coords: position,
        cuisine: tags['cuisine'] as String?,
        openingHours: _openingHours(tags),
        hasOutdoorSeating: _hasOutdoorSeating(tags),
        website: _website(tags),
      ),
      'park' => ParkPOI(
        id: id,
        name: _nameOf(tags),
        center: position,
        polygon: _closedRing(element['geometry']),
        access: tags['access'] as String?,
        surface: tags['surface'] as String?,
      ),
      'cafe' => CafePOI(
        id: id,
        name: _nameOf(tags),
        coords: position,
        openingHours: _openingHours(tags),
        hasOutdoorSeating: _hasOutdoorSeating(tags),
        website: _website(tags),
      ),
      'bar' => BarPOI(
        id: id,
        name: _nameOf(tags),
        coords: position,
        openingHours: _openingHours(tags),
        hasOutdoorSeating: _hasOutdoorSeating(tags),
        website: _website(tags),
      ),
      _ => null,
    };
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

  OpeningHours? _openingHours(Map<String, dynamic> tags) {
    String? rawOpeningHours = tags['opening_hours'];

    OpeningHours? openingHours;
    if (rawOpeningHours != null) {
      const parser = OsmOpeningHoursParser();
      openingHours = parser.tryParse(tags['opening_hours']);
    }

    return openingHours;
  }

  bool _hasOutdoorSeating(Map<String, dynamic> tags) {
    return tags['outdoor_seating'] == 'yes';
  }

  String? _website(Map<String, dynamic> tags) {
    return tags['website'] as String?;
  }
}
