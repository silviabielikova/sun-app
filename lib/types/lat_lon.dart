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
