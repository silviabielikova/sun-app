import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/presentation/widgets/poi_detail.dart';

import '../../../../shared/widgets/attribute_row.dart';
import '../../model/area/park_poi.dart';

class ParkPoiDetail extends StatelessWidget {
  const ParkPoiDetail({
    super.key,
    required this.park,
  });

  final ParkPOI park;

  @override
  Widget build(BuildContext context) {
    return PoiDetail(
      name: park.name,
      attributes: [
        if (park.access != null)
          AttributeRow(
            icon: Icons.door_front_door,
            label: 'Access',
            value: park.access!,
          ),
        if (park.surface != null)
          AttributeRow(
            icon: Icons.terrain,
            label: 'Surface',
            value: park.surface!,
          ),
      ],
    );
  }
}