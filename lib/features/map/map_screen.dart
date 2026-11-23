import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/map/ui/widgets/sun_map_overlay.dart';
import 'package:flutter_test_project/features/map/ui/widgets/sun_map.dart';
import 'package:flutter_test_project/features/map/ui/widgets/map_controller.dart';
import 'package:flutter_test_project/types/geo_bounds.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../poi/ui/widgets/poi_detail_panel.dart';
import '../poi_with_status/model/poi_with_status.dart';
import '../poi_with_status/model/poi_with_status_filter.dart';
import '../weather/model/weather_forecast.dart';
import 'ui/view_models/home_view_model.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late final HomeViewModel _vm;
  final MapController _mapController = MapController();
  bool _locationGranted = false;
  static const _focusZoom = 18.5;

  @override
  void initState() {
    super.initState();
    _vm = context.read<HomeViewModel>();
    _vm.getTodayForecast();
    _resolveLocationPermission();
  }

  Future<void> _resolveLocationPermission() async {
    var granted = false;
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      granted =
          permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (_) {}
    if (!mounted) return;
    setState(() => _locationGranted = granted);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Selector<HomeViewModel, (List<PoiWithStatus>, String)>(
            selector: (_, vm) => (vm.filteredPoisWithStatus, vm.shadeTileUrl),
            shouldRebuild: (a, b) => !identical(a.$1, b.$1) || a.$2 != b.$2,
            builder: (_, data, _) {
              return SunMap(
                controller: _mapController,
                pois: data.$1,
                shadeTileUrl: data.$2,
                myLocationEnabled: _locationGranted,
                onPoiTapped: _onPoiTapped,
                onViewportChanged: _onViewportChanged,
              );
            },
          ),
          Selector<
            HomeViewModel,
            (TimeOfDay, WeatherForecast?, PoiWithStatusFilter)
          >(
            selector: (_, vm) => (vm.selectedTime, vm.weather, vm.filter),
            builder: _buildOverlay,
          ),
          Selector<HomeViewModel, PoiWithStatus?>(
            selector: (_, vm) => vm.selectedPoiWithStatus,
            builder: _buildPoiPanel,
          ),
        ],
      ),
    );
  }

  Widget _buildOverlay(
    BuildContext context,
    (TimeOfDay, WeatherForecast?, PoiWithStatusFilter) state,
    Widget? _,
  ) {
    return SunMapOverlay(
      onZoomIn: _mapController.zoomIn,
      onZoomOut: _mapController.zoomOut,
      onResetNorth: _mapController.resetNorth,
      onGoToMyLocation: _mapController.goToMyLocation,
      bearing: _mapController.bearing,
      selectedTime: state.$1,
      onTimeChanged: _vm.setTime,
      weatherForecast: state.$2,
      filter: state.$3,
      onFilterChanged: _vm.updateFilter,
      getSearchBias: () => _mapController.cameraCenter,
      onSearchResultSelected: (r) =>
          _mapController.animateTo(r.position, zoom: _focusZoom),
      onPoiSelected: (poi) => _onPoiTapped(poi.poi.id),
      loadFavourites: _vm.getFavouritePois,
    );
  }

  Widget _buildPoiPanel(
    BuildContext context,
    PoiWithStatus? poiWithStatus,
    Widget? _,
  ) {
    return PoiDetailPanel(
      poiWithStatus: poiWithStatus,
      onFavouritePressed: _onFavouritePressed,
      onClose: _vm.clearSelection,
    );
  }

  void _onViewportChanged(GeoBounds viewport, double zoom) =>
      _vm.onViewportChanged(viewport, zoom);

  Future<void> _onPoiTapped(String poiId) async {
    final selected = await _vm.selectPoi(poiId);
    if (!mounted || selected == null) return;

    await _mapController.animateTo(
      selected.poi.position,
      zoom: _focusZoom,
      offsetMeters: 10
    );
  }

  void _onFavouritePressed() {
    final poi = _vm.selectedPoiWithStatus;
    if (poi == null) return;

    if (!_vm.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Log in to save favourites')),
      );
      return;
    }
    _vm.toggleFavourite(poi.id);
  }
}
