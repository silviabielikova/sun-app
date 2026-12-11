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

  static const PoiWithStatusFilter defaultFilter = PoiWithStatusFilter(
    poiTypes: [],
    favouritesOnly: false,
    outdoorSeatingOnly: false,
    sunExposure: null,
  );

  bool get hasActiveFilters => this != defaultFilter;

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
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PoiWithStatusFilter &&
          runtimeType == other.runtimeType &&
          setEquals(other.poiTypes.toSet(), poiTypes.toSet()) &&
          favouritesOnly == other.favouritesOnly &&
          outdoorSeatingOnly == other.outdoorSeatingOnly &&
          sunExposure == other.sunExposure;

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(poiTypes),
    favouritesOnly,
    outdoorSeatingOnly,
    sunExposure,
  );

  @override
  String toString() {
    return 'PoiWithStatusFilter{poiTypes: $poiTypes, favouritesOnly: $favouritesOnly, outdoorSeatingOnly: $outdoorSeatingOnly, sunExposureFilter: $sunExposure}';
  }
}
