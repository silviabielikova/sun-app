import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/weather/model/weather_forecast.dart';
import 'package:flutter_test_project/features/weather/ui/weather_info.dart';

import '../../../../types/lat_lon.dart';
import '../../../geo_search/model/search_result.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../../../poi_with_status/model/poi_with_status_filter.dart';
import 'sun_map_filter_controls.dart';
import '../../../../shared/widgets/map/map_navigation_controls.dart';

class SunMapOverlay extends StatelessWidget {
  const SunMapOverlay({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetNorth,
    required this.onGoToMyLocation,
    required this.bearing,
    required this.selectedTime,
    required this.onTimeChanged,
    required this.weatherForecast,
    required this.filter,
    required this.onFilterChanged,
    required this.getSearchBias,
    required this.onSearchResultSelected,
    required this.onFavouriteSelected,
    required this.loadFavourites,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onResetNorth;
  final Future<bool> Function() onGoToMyLocation;
  final ValueListenable<double> bearing;

  final TimeOfDay selectedTime;
  final ValueChanged<TimeOfDay> onTimeChanged;

  final WeatherForecast? weatherForecast;

  final PoiWithStatusFilter filter;
  final ValueChanged<PoiWithStatusFilter> onFilterChanged;

  final LatLon? Function() getSearchBias;
  final ValueChanged<SearchResult> onSearchResultSelected;
  final ValueChanged<PoiWithStatus> onFavouriteSelected;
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
            child: MapNavigationControls(
              onZoomIn: onZoomIn,
              onZoomOut: onZoomOut,
              onResetNorth: onResetNorth,
              onGoToMyLocation: onGoToMyLocation,
              bearing: bearing,
            ),
          ),
          if (weatherForecast != null)
            Align(
              alignment: Alignment.topLeft,
              child: WeatherInfo(weather: weatherForecast!.at(selectedTime)),
            ),
          Align(
            alignment: Alignment.bottomLeft,
            child: SunMapFilterControls(
              selectedTime: selectedTime,
              onTimeChanged: onTimeChanged,
              filter: filter,
              onFilterChanged: onFilterChanged,
              getSearchBias: getSearchBias,
              onSearchResultSelected: onSearchResultSelected,
              onFavouriteSelected: onFavouriteSelected,
              loadFavourites: loadFavourites,
            ),
          ),
        ],
      ),
    );
  }
}
