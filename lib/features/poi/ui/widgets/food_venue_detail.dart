import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/ui/widgets/opening_hours_info.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/attribute_row.dart';
import '../../model/point/food_venue.dart';
import 'poi_detail.dart';

class FoodVenueDetail extends StatelessWidget {
  const FoodVenueDetail({
    super.key,
    required this.poi,
    required this.isFavourite,
    required this.onFavouritePressed,
  });

  final FoodVenuePOI poi;
  final bool isFavourite;
  final VoidCallback onFavouritePressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PoiDetail(
      name: poi.name,
      website: poi.website,
      attributes: [
        if (poi.hasOutdoorSeating != null)
          AttributeRow(
            icon: Icons.deck,
            label: l10n.attributeOutdoorSeating,
            //TODO: enum + displayName
            value: poi.hasOutdoorSeating! ? l10n.valueYes : l10n.valueNo,
          ),
        if (poi.openingHours != null)
          OpeningHoursInfo(openingHours: poi.openingHours!),
      ],
      isFavourite: isFavourite,
      onFavouritePressed: onFavouritePressed,
      type: poi.type,
    );
  }
}
