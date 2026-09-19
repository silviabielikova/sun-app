import 'package:flutter_test_project/features/poi/model/poi_type.dart';

import 'area_poi.dart';

class ParkPOI extends AreaPOI {
  const ParkPOI({
    required super.id,
    required super.name,
    required super.center,
    required super.inShade,
    super.polygon,
    this.access,
    this.surface,
  }) : super(type: POIType.park);

  final String? access;
  final String? surface;

  @override
  ParkPOI copyWithShade(bool? shade) => ParkPOI(
    id: id,
    name: name,
    center: center,
    inShade: shade,
    polygon: polygon,
    access: access,
    surface: surface,
  );
}
