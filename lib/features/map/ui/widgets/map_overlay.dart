import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/weather/model/weather_forecast.dart';
import 'package:flutter_test_project/features/weather/ui/weather_info.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../types/lat_lon.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../../../poi_with_status/model/poi_with_status_filter.dart';
import 'map_filter_controls.dart';
import 'map_navigation_controls.dart';

class MapOverlay extends StatelessWidget {
  const MapOverlay({
    super.key,
    required this.controller,
    required this.selectedTime,
    required this.onTimeChanged,
    required this.weatherForecast,
    required this.filter,
    required this.onFilterChanged,
    required this.loadFavourites,
  });

  final MapLibreMapController controller;

  final TimeOfDay selectedTime;
  final ValueChanged<TimeOfDay> onTimeChanged;

  final WeatherForecast? weatherForecast;

  final PoiWithStatusFilter filter;
  final ValueChanged<PoiWithStatusFilter> onFilterChanged;

  final Future<List<PoiWithStatus>> Function() loadFavourites;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.all(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: MapNavigationControls(controller: controller),
          ),
          if (weatherForecast != null)
            Align(
              alignment: Alignment.topLeft,
              child: WeatherInfo(weather: weatherForecast!.at(selectedTime)),
            ),
          Align(
            alignment: Alignment.bottomLeft,
            child: MapFilterControls(
              selectedTime: selectedTime,
              onTimeChanged: onTimeChanged,
              filter: filter,
              onFilterChanged: onFilterChanged,
              getSearchBias: () {
                final target = controller.cameraPosition?.target;
                return target == null
                    ? null
                    : LatLon(target.latitude, target.longitude);
              },
              onSearchResultSelected: (r) => controller.animateCamera(
                CameraUpdate.newLatLngZoom(
                  LatLng(r.position.latitude, r.position.longitude),
                  18.5,
                ),
              ),
              onFavouriteSelected: (poi) => controller.animateCamera(
                CameraUpdate.newLatLngZoom(
                  LatLng(poi.poi.position.latitude, poi.poi.position.longitude),
                  18.5,
                ),
              ),
              loadFavourites: loadFavourites,
            ),
          ),
        ],
      ),
    );
  }
}
