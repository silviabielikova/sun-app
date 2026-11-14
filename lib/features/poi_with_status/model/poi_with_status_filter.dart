import 'package:flutter/foundation.dart';
import 'package:flutter_test_project/features/poi/model/poi_type.dart';
import 'package:flutter_test_project/features/poi_with_status/model/sun_exposure_filter.dart';

@immutable
class PoiWithStatusFilter {
  const PoiWithStatusFilter({
    required this.poiTypes,
    required this.favouritesOnly,
    required this.outdoorSeatingOnly,
    required this.sunExposureFilter,
  });

  final List<POIType> poiTypes;
  final bool favouritesOnly;
  final bool outdoorSeatingOnly;
  final SunExposureFilter sunExposureFilter;

  bool get hasActiveFilters =>
      poiTypes.isNotEmpty ||
      favouritesOnly ||
      outdoorSeatingOnly ||
      sunExposureFilter != SunExposureFilter.wherever;

  PoiWithStatusFilter copyWith({
    List<POIType>? poiTypes,
    bool? favouritesOnly,
    bool? outdoorSeatingOnly,
    SunExposureFilter? sunExposureFilter,
  }) {
    return PoiWithStatusFilter(
      poiTypes: poiTypes ?? this.poiTypes,
      favouritesOnly: favouritesOnly ?? this.favouritesOnly,
      outdoorSeatingOnly: outdoorSeatingOnly ?? this.outdoorSeatingOnly,
      sunExposureFilter: sunExposureFilter ?? this.sunExposureFilter,
    );
  }

  @override
  String toString() {
    return 'PoiWithStatusFilter{poiTypes: $poiTypes, favouritesOnly: $favouritesOnly, outdoorSeatingOnly: $outdoorSeatingOnly, sunExposureFilter: $sunExposureFilter}';
  }
}
