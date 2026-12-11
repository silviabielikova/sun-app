import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/map/ui/widgets/map_controller.dart';
import 'package:flutter_test_project/features/map/ui/widgets/sun_map.dart';
import 'package:flutter_test_project/features/map/ui/widgets/sun_map_filter_controls.dart';
import 'package:flutter_test_project/features/weather/model/weather_forecast.dart';
import 'package:flutter_test_project/features/weather/ui/conditions_card.dart';
import 'package:flutter_test_project/shared/widgets/map/map_navigation_controls.dart';
import 'package:flutter_test_project/types/geo_bounds.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../../shared/utils/sun_times.dart';
import '../poi_with_status/ui/widgets/poi_detail_panel.dart';
import '../poi_with_status/model/poi_with_status.dart';
import '../poi_with_status/model/poi_with_status_filter.dart';
import 'ui/view_models/home_view_model.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const _focusZoom = 18.5;

  late final HomeViewModel _vm;
  final MapController _mapController = MapController();
  bool _locationGranted = false;
  FilterControlType? _activeFilterControl;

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
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [_buildMap(), _buildOverlay(), _buildPoiPanel()]),
    );
  }

  Widget _buildMap() {
    return Selector<HomeViewModel, (List<PoiWithStatus>, String)>(
      selector: (_, vm) => (vm.filteredPoisWithStatus, vm.shadeTileUrl),
      shouldRebuild: (a, b) => !identical(a.$1, b.$1) || a.$2 != b.$2,
      builder: (_, data, _) => SunMap(
        controller: _mapController,
        pois: data.$1,
        shadeTileUrl: data.$2,
        myLocationEnabled: _locationGranted,
        onPoiTapped: _onPoiTapped,
        onViewportChanged: _onViewportChanged,
        onMapTap: _onMapTapped,
      ),
    );
  }

  Widget _buildOverlay() {
    return SafeArea(
      minimum: const EdgeInsets.all(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildWeatherInfo(),
          _buildNavigationControls(),
          _buildFilterControls(),
        ],
      ),
    );
  }

  Widget _buildWeatherInfo() {
    return Selector<HomeViewModel, (TimeOfDay, WeatherForecast?, SunTimes, bool)>(
      selector: (_, vm) => (
      vm.committedTime,
      vm.weather,
      vm.sunTimes,
      vm.isNight,
      ),
      builder: (_, data, _) {
        final (time, forecast, sunTimes, isNight) = data;

        return Align(
          alignment: Alignment.topLeft,
          child: ConditionsCard(
            sunTimes: sunTimes,
            weather: forecast?.at(time),
            isNight: isNight,
          ),
        );
      },
    );
  }

  Widget _buildNavigationControls() {
    return Align(
      alignment: Alignment.centerRight,
      child: MapNavigationControls(
        onZoomIn: _mapController.zoomIn,
        onZoomOut: _mapController.zoomOut,
        onResetNorth: _mapController.resetNorth,
        onGoToMyLocation: _mapController.goToMyLocation,
        bearing: _mapController.bearing,
      ),
    );
  }

  Widget _buildFilterControls() {
    return Selector<HomeViewModel, (TimeOfDay, TimeOfDay, PoiWithStatusFilter)>(
      selector: (_, vm) => (vm.selectedTime, vm.now, vm.filter),
      builder: (_, data, _) => Align(
        alignment: Alignment.bottomLeft,
        child: SunMapFilterControls(
          activeControl: _activeFilterControl,
          onControlChanged: _onFilterControlChanged,
          selectedTime: data.$1,
          onTimeChanged: _vm.setTime,
          filter: data.$3,
          onFilterChanged: _vm.updateFilter,
          getSearchBias: () => _mapController.cameraCenter,
          onSearchResultSelected: (position) =>
              _mapController.animateTo(position, zoom: _focusZoom),
          onPoiSelected: (poi) => _onPoiTapped(poi.id),
          loadFavourites: _vm.getFavouritePois,
          currentTime: data.$2,
        ),
      ),
    );
  }

  Widget _buildPoiPanel() {
    return Selector<HomeViewModel, PoiWithStatus?>(
      selector: (_, vm) => vm.selectedPoiWithStatus,
      builder: (_, poiWithStatus, _) => PoiDetailPanel(
        poiWithStatus: poiWithStatus,
        onFavouritePressed: _onFavouritePressed,
        onClose: _vm.clearSelection,
      ),
    );
  }

  void _onFilterControlChanged(FilterControlType? control) {
    if (control != null) {
      _vm.clearSelection();
    }
    setState(() => _activeFilterControl = control);
  }

  void _onViewportChanged(GeoBounds viewport, double zoom) =>
      _vm.onViewportChanged(viewport, zoom);

  void _onMapTapped() {
    _vm.clearSelection();
    if (_activeFilterControl != null) {
      setState(() => _activeFilterControl = null);
    }
  }

  Future<void> _onPoiTapped(String poiId) async {
    if (_activeFilterControl != null) {
      setState(() => _activeFilterControl = null);
    }

    final selected = await _vm.selectPoi(poiId);
    if (!mounted || selected == null) return;

    await _mapController.animateTo(
      selected.poi.anchorPosition,
      zoom: _focusZoom,
      offsetMeters: 16,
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
