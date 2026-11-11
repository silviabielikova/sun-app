import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/map/ui/view_models/home_view_model.dart';
import 'package:flutter_test_project/features/poiWithStatus/model/poi_with_status.dart';
import 'package:flutter_test_project/features/poiWithStatus/model/poi_with_status_filter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:provider/provider.dart';

import '../../../../core/config/constants.dart';
import '../../../poi/ui/widgets/poi_detail_panel.dart';
import '../../../weather/model/weather_forecast.dart';
import '../sun_map_layers.dart';
import 'map_overlay.dart';

class SunMap extends StatefulWidget {
  const SunMap({super.key});

  @override
  State<SunMap> createState() => _SunMapState();
}

class _SunMapState extends State<SunMap> {
  late final HomeViewModel _viewModel;
  MapLibreMapController? _controller;
  SunMapLayers? _layers;
  bool _mapReady = false;

  Timer? _cameraDebounce;
  Timer? _timeDebounce;

  bool _permissionResolved = false;
  bool _locationGranted = false;

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<HomeViewModel>();
    _viewModel.getTodayForecast();
    _resolveLocationPermission();
  }

  @override
  void dispose() {
    _cameraDebounce?.cancel();
    _timeDebounce?.cancel();
    _controller?.onFeatureTapped.remove(_onFeatureTapped);
    super.dispose();
  }

  Future<void> _resolveLocationPermission() async {
    var granted = false;
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      granted = permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (_) {
    }

    if (!mounted) return;
    setState(() {
      _locationGranted = granted;
      _permissionResolved = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_permissionResolved) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(
      children: [
        MapLibreMap(
          initialCameraPosition: const CameraPosition(
            target: LatLng(AppConstants.targetLat, AppConstants.targetLon),
            zoom: 15,
          ),
          minMaxZoomPreference: const MinMaxZoomPreference(12, 19),
          styleString: AppConstants.basemapTilesUrl,
          onMapCreated: _onMapCreated,
          onStyleLoadedCallback: _onStyleLoaded,
          onCameraIdle: _onCameraIdle,
          panInertia: PanInertia.short,
          myLocationEnabled: _locationGranted,
          myLocationTrackingMode: MyLocationTrackingMode.tracking,
        ),
        if (_mapReady)
          Selector<HomeViewModel, List<PoiWithStatus>>(
            selector: (_, vm) => vm.poisWithStatus,
            shouldRebuild: (prev, next) => true,
            builder: (context, currentPois, _) {
              _layers?.setPois(currentPois);
              return const SizedBox.shrink();
            },
          ),
        if (_controller != null)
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
    );
  }

  Widget _buildOverlay(
    BuildContext context,
    (TimeOfDay, WeatherForecast?, PoiWithStatusFilter filter) state,
    Widget? _,
  ) {
    return MapOverlay(
      controller: _controller!,
      selectedTime: state.$1,
      weatherForecast: state.$2,
      onTimeChanged: _onTimeChanged,
      filter: state.$3,
      onFilterChanged: _viewModel.updateFilter,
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
      onClose: _viewModel.clearSelection,
    );
  }

  void _onMapCreated(MapLibreMapController controller) {
    _controller = controller;
    _layers = SunMapLayers(controller);
    controller.onFeatureTapped.add(_onFeatureTapped);
    setState(() {});
  }

  Future<void> _onStyleLoaded() async {
    setState(() {
      _mapReady = true;
    });

    await _layers?.addAll(_viewModel.shadeTileUrl);
    await _fetchAndUpdatePOIs();
  }

  void _onCameraIdle() {
    if (!_mapReady) return;
    _cameraDebounce?.cancel();
    _cameraDebounce = Timer(
      const Duration(milliseconds: 200),
      _fetchAndUpdatePOIs,
    );
  }

  void _onFeatureTapped(
    Point<double> point,
    LatLng coordinates,
    String id,
    String layerId,
    Annotation? annotation,
  ) {
    _viewModel.selectPoi(id);
  }

  void _onTimeChanged(TimeOfDay time) {
    _viewModel.setTime(time);
    _timeDebounce?.cancel();
    _timeDebounce = Timer(const Duration(milliseconds: 100), () async {
      await _layers?.updateShadow(_viewModel.shadeTileUrl);
      await _updateShades();
    });
  }

  void _onFavouritePressed() {
    final poi = _viewModel.selectedPoiWithStatus;
    if (poi == null) return;

    if (!_viewModel.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Log in to save favourites')),
      );
      return;
    }

    _viewModel.toggleFavourite(poi.id);
  }

  Future<void> _fetchAndUpdatePOIs() async {
    final controller = _controller;
    if (controller == null) return;

    final bounds = await controller.getVisibleRegion();

    await _viewModel.fetchAndUpdatePOIs(
      south: bounds.southwest.latitude,
      west: bounds.southwest.longitude,
      north: bounds.northeast.latitude,
      east: bounds.northeast.longitude,
    );
    if (!mounted) return;

    await _layers?.setPois(_viewModel.poisWithStatus);
  }

  Future<void> _updateShades() async {
    final controller = _controller;
    if (controller == null) return;

    await _viewModel.updateShades();
    if (!mounted) return;

    await _layers?.setPois(_viewModel.poisWithStatus);
  }
}
