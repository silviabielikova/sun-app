import 'package:flutter_test_project/features/poi/model/poi_type.dart';

import 'area_poi.dart';

class OutdoorSeatingPOI extends AreaPOI {
  const OutdoorSeatingPOI({
    required super.id,
    required super.name,
    required super.position,
    super.polygon,
    this.access,
  }) : super(type: POIType.outdoorSeating);

  final String? access;

  @override
  String toString() {
    return 'OutdoorSeatingPOI{access: $access}';
  }
}
