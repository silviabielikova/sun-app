import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/ui/widgets/poi_detail.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/attribute_row.dart';
import '../../model/area/park_poi.dart';

class OutdoorSeatingPoiDetail extends StatelessWidget {
  const OutdoorSeatingPoiDetail({
    super.key,
    required this.outdoorSeating,
    required this.isFavourite,
    required this.onFavouritePressed,
  });

  final ParkPOI outdoorSeating;
  final bool isFavourite;
  final VoidCallback onFavouritePressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PoiDetail(
      name: outdoorSeating.name,
      attributes: [
        if (outdoorSeating.access != null)
          AttributeRow(
            icon: Icons.door_front_door,
            label: l10n.attributeAccess,
            value: outdoorSeating.access!,
          ),
      ],
      isFavourite: isFavourite,
      onFavouritePressed: onFavouritePressed,
      type: outdoorSeating.type,
    );
  }
}
