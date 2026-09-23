import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../model/point/restaurant_poi.dart';

class RestaurantPoiDetail extends StatelessWidget {
  const RestaurantPoiDetail({super.key, required this.restaurant});

  final RestaurantPOI restaurant;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(restaurant.name),
        Text(restaurant.coords.toString()),
        Text(restaurant.hasOutdoorSeating.toString()),
        Text(restaurant.cuisine ?? "unknown cuisine"),
      ],
    );
  }
}