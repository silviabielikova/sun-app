import 'package:flutter/foundation.dart';
import 'package:flutter_test_project/features/poi/model/poi_type.dart';

import '../../shadow/model/sun_exposure.dart';

@immutable
class PoiWithStatusFilter {
  const PoiWithStatusFilter({
    required this.poiTypes,
    required this.favouritesOnly,
    required this.outdoorSeatingOnly,
    required this.sunExposure,
  });

  final List<POIType> poiTypes;
  final bool favouritesOnly;
  final bool outdoorSeatingOnly;
  final SunExposure? sunExposure;

  bool get hasActiveFilters =>
      poiTypes.isNotEmpty ||
      favouritesOnly ||
      outdoorSeatingOnly ||
      sunExposure != null;

  PoiWithStatusFilter copyWith({
    List<POIType>? poiTypes,
    bool? favouritesOnly,
    bool? outdoorSeatingOnly,
    SunExposure? sunExposure,
    bool clearSunExposure = false,
  }) {
    return PoiWithStatusFilter(
      poiTypes: poiTypes ?? this.poiTypes,
      favouritesOnly: favouritesOnly ?? this.favouritesOnly,
      outdoorSeatingOnly: outdoorSeatingOnly ?? this.outdoorSeatingOnly,
      sunExposure: clearSunExposure ? null : (sunExposure ?? this.sunExposure),
    );
  }

  @override
  String toString() {
    return 'PoiWithStatusFilter{poiTypes: $poiTypes, favouritesOnly: $favouritesOnly, outdoorSeatingOnly: $outdoorSeatingOnly, sunExposureFilter: $sunExposure}';
  }
}
