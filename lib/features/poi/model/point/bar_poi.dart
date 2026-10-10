import 'package:flutter_test_project/features/poi/model/poi_type.dart';
import 'package:flutter_test_project/features/poi/model/point/point_poi.dart';

class BarPOI extends PointPOI {
  const BarPOI({
    required super.id,
    required super.name,
    required super.coords,
    required super.inShade,
    this.openingHours,
    this.hasOutdoorSeating,
    this.website,
  }) : super(type: POIType.cafe);

  final String? openingHours;
  final bool? hasOutdoorSeating;
  final String? website;

  @override
  BarPOI copyWithShade(bool? shade) => BarPOI(
    id: id,
    name: name,
    coords: coords,
    inShade: shade,
    openingHours: openingHours,
    hasOutdoorSeating: hasOutdoorSeating,
    website: website,
  );
}
