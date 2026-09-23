import 'package:flutter/material.dart';

import '../../../../shared/widgets/attribute_row.dart';
import '../../model/point/restaurant_poi.dart';
import 'poi_detail.dart';

class RestaurantPoiDetail extends StatelessWidget {
  const RestaurantPoiDetail({
    super.key,
    required this.restaurant,
  });

  final RestaurantPOI restaurant;

  @override
  Widget build(BuildContext context) {
    return PoiDetail(
      name: restaurant.name,
      website: restaurant.website,
      attributes: [
        if (restaurant.cuisine != null)
          AttributeRow(
            icon: Icons.restaurant_menu,
            label: 'Cuisine',
            value: restaurant.cuisine!,
          ),
        if (restaurant.openingHours != null)
          AttributeRow(
            icon: Icons.schedule,
            label: 'Opening hours',
            value: restaurant.openingHours!,
          ),
        if (restaurant.hasOutdoorSeating != null)
          AttributeRow(
            icon: Icons.deck,
            label: 'Outdoor seating',
            value: restaurant.hasOutdoorSeating! ? 'Yes' : 'No',
          ),
      ],
    );
  }
}