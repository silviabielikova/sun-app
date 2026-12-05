import 'package:flutter/foundation.dart';

import '../../poi/model/poi.dart';
import '../../shadow/model/sun_exposure.dart';

@immutable
class PoiWithStatus {
  const PoiWithStatus({
    required this.poi,
    required this.isFavourite,
    this.sunExposure = SunExposure.unknown,
  });

  final POI poi;
  final bool isFavourite;
  final SunExposure sunExposure;

  String get id => poi.id;

  @override
  bool operator ==(Object other) =>
      other is PoiWithStatus &&
      other.poi == poi &&
      other.isFavourite == isFavourite &&
      other.sunExposure == sunExposure;

  @override
  int get hashCode => Object.hash(poi, isFavourite, sunExposure);

  PoiWithStatus copyWith({bool? isFavourite, SunExposure? sunExposure}) =>
      PoiWithStatus(
        poi: poi,
        isFavourite: isFavourite ?? this.isFavourite,
        sunExposure: sunExposure ?? this.sunExposure,
      );

  @override
  String toString() {
    return 'PoiWithStatus{poi: ${poi.name}, isFavourite: $isFavourite, sunExposure: $sunExposure}';
  }
}
