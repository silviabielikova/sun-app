import 'lat_lon.dart';

class GeoBounds {
  const GeoBounds({
    required this.south,
    required this.west,
    required this.north,
    required this.east,
  });

  final double south;
  final double west;
  final double north;
  final double east;

  GeoBounds inflate(double factor) {
    final dLat = (north - south) * factor;
    final dLon = (east - west) * factor;
    return GeoBounds(
      south: (south - dLat).clamp(-90.0, 90.0),
      west: (west - dLon).clamp(-180.0, 180.0),
      north: (north + dLat).clamp(-90.0, 90.0),
      east: (east + dLon).clamp(-180.0, 180.0),
    );
  }

  bool containsBounds(GeoBounds other) =>
      other.south >= south &&
      other.north <= north &&
      other.west >= west &&
      other.east <= east;

  factory GeoBounds.around(LatLon center, {required double radiusMeters}) {
    final north = center.offset(meters: radiusMeters, bearingDegrees: 0);
    final south = center.offset(meters: radiusMeters, bearingDegrees: 180);
    final east = center.offset(meters: radiusMeters, bearingDegrees: 90);
    final west = center.offset(meters: radiusMeters, bearingDegrees: 270);

    return GeoBounds(
      south: south.latitude.clamp(-90.0, 90.0),
      west: west.longitude.clamp(-180.0, 180.0),
      north: north.latitude.clamp(-90.0, 90.0),
      east: east.longitude.clamp(-180.0, 180.0),
    );
  }
}
