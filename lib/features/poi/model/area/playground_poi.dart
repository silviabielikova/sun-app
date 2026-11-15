import 'package:flutter_test_project/features/poi/model/poi_type.dart';

import 'area_poi.dart';

class PlaygroundPOI extends AreaPOI {
  const PlaygroundPOI({
    required super.id,
    required super.name,
    required super.position,
    super.polygon,
    this.access,
    this.surface,
  }) : super(type: POIType.playground);

  final String? access;
  final String? surface;

  @override
  String toString() {
    return 'PlaygroundPOI{access: $access, surface: $surface}';
  }
}
