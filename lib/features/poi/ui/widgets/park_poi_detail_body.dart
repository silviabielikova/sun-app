import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/ui/widgets/poi_detail_body.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/attribute_row.dart';
import '../../model/area/park_poi.dart';

class ParkPoiDetailBody extends StatelessWidget {
  const ParkPoiDetailBody({super.key, required this.park});

  final ParkPOI park;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PoiDetailBody(
      attributes: [
        if (park.access != null)
          AttributeRow(
            icon: Icons.door_front_door,
            label: l10n.attributeAccess,
            //TODO
            value: park.access!,
          ),
        if (park.surface != null)
          AttributeRow(
            icon: Icons.terrain,
            label: l10n.attributeSurface,
            //TODO
            value: park.surface!,
          ),
      ],
    );
  }
}
