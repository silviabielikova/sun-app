import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/presentation/widgets/opening_hours_info.dart';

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
    return PoiDetail(
      name: poi.name,
      website: poi.website,
      attributes: [
        if (poi.cuisine != null)
          AttributeRow(
            icon: Icons.restaurant_menu,
            label: 'Cuisine',
            value: poi.cuisine!,
          ),
        if (poi.openingHours != null)
          OpeningHoursInfo(openingHours: poi.openingHours!),
        if (poi.hasOutdoorSeating != null)
          AttributeRow(
            icon: Icons.deck,
            label: 'Outdoor seating',
            value: poi.hasOutdoorSeating! ? 'Yes' : 'No',
          ),
      ],
      isFavourite: isFavourite,
      onFavouritePressed: onFavouritePressed,
    );
  }
}
