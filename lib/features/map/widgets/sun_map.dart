import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/map/view_models/home_view_model.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:provider/provider.dart';

import '../../../core/config/constants.dart';
import '../../poi/model/poi.dart';
import '../../poi/presentation/widgets/poi_detail_panel.dart';
import '../../weather/model/weather_forecast.dart';
import '../sun_map_layers.dart';
import '../types/filter_control_types.dart';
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

  @override
  void initState() {
    super.initState();
    _viewModel = context.read<HomeViewModel>();
    _viewModel.getTodayForecast();
  }

  @override
  void dispose() {
    _cameraDebounce?.cancel();
    _timeDebounce?.cancel();
    _controller?.onFeatureTapped.remove(_onFeatureTapped);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MapLibreMap(
          initialCameraPosition: const CameraPosition(
            target: LatLng(targetLat, targetLon),
            zoom: 15,
          ),
          minMaxZoomPreference: const MinMaxZoomPreference(12, 19),
          styleString: basemapTilesUrl,
          onMapCreated: _onMapCreated,
          onStyleLoadedCallback: _onStyleLoaded,
          onCameraIdle: _onCameraIdle,
        ),
        if (_controller != null)
          Selector<
            HomeViewModel,
            (FilterControlType?, TimeOfDay, WeatherForecast?)
          >(
            selector: (_, vm) =>
                (vm.activeControl, vm.selectedTime, vm.weather),
            builder: _buildOverlay,
          ),
        Selector<HomeViewModel, (POI?, bool)>(
          selector: (_, vm) {
            final poi = vm.selectedPoi;
            return (poi, poi != null && vm.isFavourite(poi.id));
          },
          builder: _buildPoiPanel,
        ),
      ],
    );
  }

  Widget _buildOverlay(
    BuildContext context,
    (FilterControlType?, TimeOfDay, WeatherForecast?) state,
    Widget? _,
  ) {
    return MapOverlay(
      controller: _controller!,
      chosenFilterControl: state.$1,
      selectedTime: state.$2,
      weatherForecast: state.$3,
      onFilterControlPressed: _viewModel.selectControl,
      onTimeChanged: _onTimeChanged,
    );
  }

  Widget _buildPoiPanel(BuildContext context, (POI?, bool) state, Widget? _) {
    final (poi, isFavourite) = state;
    return PoiDetailPanel(
      poi: poi,
      isFavourite: isFavourite,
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
    await _layers?.addAll(_viewModel.shadeTileUrl);
    await _fetchAndUpdatePOIs();
    _mapReady = true;
  }

  void _onCameraIdle() {
    if (!_mapReady) return;
    _cameraDebounce?.cancel();
    _cameraDebounce = Timer(
      const Duration(milliseconds: 500),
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
    _timeDebounce = Timer(const Duration(milliseconds: 300), () async {
      await _layers?.updateShadow(_viewModel.shadeTileUrl);
      await _fetchAndUpdatePOIs();
    });
  }

  void _onFavouritePressed() {
    final poi = _viewModel.selectedPoi;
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

    await _layers?.setPois(_viewModel.pois, _viewModel.shades);
  }
}
