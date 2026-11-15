import 'package:flutter_test_project/features/poi/model/poi_type.dart';

import 'area_poi.dart';

class ParkPOI extends AreaPOI {
  const ParkPOI({
    required super.id,
    required super.name,
    required super.position,
    super.polygon,
    this.access,
    this.surface,
  }) : super(type: POIType.park);

  final String? access;
  final String? surface;

  @override
  String toString() {
    return 'ParkPOI{access: $access, surface: $surface}';
  }
}
