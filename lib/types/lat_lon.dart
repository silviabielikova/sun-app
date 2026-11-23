import 'dart:math' as math;

import 'package:flutter/foundation.dart';

@immutable
class LatLon {
  final double latitude;
  final double longitude;

  const LatLon(this.latitude, this.longitude);

  factory LatLon.fromJson(Map<String, dynamic> json) {
    return LatLon(
      (json['latitude'] as num).toDouble(),
      (json['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
  };

  double distanceTo(LatLon other) {
    const earthRadius = 6371000.0;
    double rad(double deg) => deg * math.pi / 180;

    final dLat = rad(other.latitude - latitude);
    final dLon = rad(other.longitude - longitude);
    final h =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(latitude)) *
            math.cos(rad(other.latitude)) *
            math.pow(math.sin(dLon / 2), 2);

    return 2 * earthRadius * math.asin(math.sqrt(h));
  }

  LatLon offset({required double meters, required double bearingDegrees}) {
    const metersPerDegreeLat = 111320.0;
    final bearingRad = bearingDegrees * math.pi / 180.0;
    final latRad = latitude * math.pi / 180.0;

    final dLat = (meters * math.cos(bearingRad)) / metersPerDegreeLat;
    final dLon =
        (meters * math.sin(bearingRad)) /
        (metersPerDegreeLat * math.cos(latRad));

    return LatLon(latitude + dLat, longitude + dLon);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LatLon &&
          runtimeType == other.runtimeType &&
          latitude == other.latitude &&
          longitude == other.longitude;

  @override
  int get hashCode => latitude.hashCode ^ longitude.hashCode;

  @override
  String toString() => 'LatLon($latitude, $longitude)';
}
