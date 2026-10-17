import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test_project/features/map/view_models/home_view_model.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:provider/provider.dart';

import '../../../core/config/constants.dart';
import '../../poi/model/area/area_poi.dart';
import '../../poi/model/poi.dart';
import '../../poi/model/point/point_poi.dart';
import '../../poi/presentation/poi_geojson_mapper.dart';
import '../../poi/presentation/poi_type_visual.dart';
import '../../poi/presentation/widgets/poi_detail_panel.dart';
import '../../weather/model/weather_forecast.dart';
import '../types/filter_control_types.dart';
import 'map_overlay.dart';

const pointPOISourceId = 'poi-source';
const areaPOISourceId = 'poi-polygon-source';

class SunMap extends StatefulWidget {
  const SunMap({super.key});

  @override
  State<SunMap> createState() => _SunMapState();
}

class _SunMapState extends State<SunMap> {
  MapLibreMapController? _controller;
  bool _layersReady = false;
  bool _initialLoadDone = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    final viewModel = context.read<HomeViewModel>();
    viewModel.getTodayForecast();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.read<HomeViewModel>();

    return Stack(
      children: [
        MapLibreMap(
          initialCameraPosition: const CameraPosition(
            target: LatLng(targetLat, targetLon),
            zoom: 15,
          ),
          minMaxZoomPreference: const MinMaxZoomPreference(12, 19),
          styleString: basemapTilesUrl,
          onMapCreated: (controller) {
            _controller = controller;
            _controller!.onFeatureTapped.add(_onFeatureTapped);
            setState(() {});
          },
          onStyleLoadedCallback: () async {
            await _addSources();
            await _registerPoiIcons();
            await _addLayers();
            _layersReady = true;
            await _fetchAndUpdatePOIs();
            _initialLoadDone = true;
          },
          onCameraIdle: () {
            if (_layersReady && _initialLoadDone) {
              _debounce?.cancel();
              _debounce = Timer(
                const Duration(milliseconds: 500),
                _fetchAndUpdatePOIs,
              );
            }
          },
        ),
        if (_controller != null)
          Selector<
            HomeViewModel,
            (FilterControlType?, TimeOfDay, WeatherForecast?)
          >(
            selector: (_, vm) =>
                (vm.activeControl, vm.selectedTime, vm.weather),
            builder: (context, state, _) => MapOverlay(
              controller: _controller!,
              chosenFilterControl: state.$1,
              selectedTime: state.$2,
              weatherForecast: state.$3,
              onFilterControlPressed: viewModel.selectControl,
              onTimeChanged: (time) async {
                viewModel.setTime(time);
                await _updateShadowSource();
                await _fetchAndUpdatePOIs();
              },
            ),
          ),
        Selector<HomeViewModel, POI?>(
          selector: (_, vm) => vm.selectedPoi,
          builder: (_, poi, __) =>
              PoiDetailPanel(poi: poi, onClose: viewModel.clearSelection),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller?.onFeatureTapped.remove(_onFeatureTapped);
    super.dispose();
  }

  Future<void> _registerPoiIcons() async {
    for (final visual in POITypeIcons.values) {
      final bytes = await rootBundle.load(visual.iconAssetPath);
      await _controller?.addImage(visual.iconName, bytes.buffer.asUint8List());
    }
  }

  Future<void> _addSources() async {
    await _addPointPOISource();
    await _addAreaPOISource();
  }

  Future<void> _addAreaPOISource() async {
    await _controller?.addSource(
      areaPOISourceId,
      GeojsonSourceProperties(
        data: <String, dynamic>{
          'type': 'FeatureCollection',
          'features': <dynamic>[],
        },
      ),
    );
  }

  Future<void> _addPointPOISource() async {
    await _controller?.addSource(
      pointPOISourceId,
      GeojsonSourceProperties(
        data: <String, dynamic>{
          'type': 'FeatureCollection',
          'features': <dynamic>[],
        },
      ),
    );
  }

  Future<void> _addLayers() async {
    await _addPolygonLayer();
    await _addShadowLayer();
    await _addMarkerLayers();
  }

  Future<void> _addPolygonLayer() async {
    await _controller?.addFillLayer(
      areaPOISourceId,
      'poi-polygon-layer',
      FillLayerProperties(
        fillColor: [Expressions.get, 'color'],
        fillOpacity: 0.2,
        fillOutlineColor: [Expressions.get, 'color'],
      ),
      minzoom: 14,
    );
  }

  Future<void> _addMarkerLayers() async {
    // background circle
    await _controller?.addLayer(
      pointPOISourceId,
      'poi-circle-layer',
      CircleLayerProperties(
        circleRadius: 14,
        circleColor: [Expressions.get, 'color'],
        circleStrokeColor: '#ffffff',
        circleStrokeWidth: 2,
      ),
      minzoom: 18,
    );

    // category icon on top of the circle
    await _controller?.addLayer(
      pointPOISourceId,
      'poi-icon-layer',
      SymbolLayerProperties(
        iconImage: [Expressions.get, 'icon'],
        iconSize: 1,
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
      ),
      minzoom: 18,
    );

    // label below marker
    await _controller?.addLayer(
      pointPOISourceId,
      'poi-label-layer',
      SymbolLayerProperties(
        textField: [Expressions.get, 'name'],
        textSize: 12,
        textOffset: [0, 1.6],
        textAnchor: 'top',
        textOptional: true,
        textFont: ['Noto Sans Regular'],
        textColor: '#333333',
        textHaloColor: '#ffffff',
        textHaloWidth: 1.5,
      ),
      minzoom: 18,
    );
  }

  Future<void> _addShadowSource() async {
    final vm = context.read<HomeViewModel>();
    await _controller!.addSource(
      'shadow-source',
      RasterSourceProperties(
        tiles: [vm.shadeTileUrl],
        tileSize: shadowTileSize.toDouble(),
      ),
    );
  }

  Future<void> _addShadowLayer() async {
    await _addShadowSource();
    await _controller!.addRasterLayer(
      'shadow-source',
      'shadow-layer',
      const RasterLayerProperties(),
      minzoom: 17,
    );
  }

  Future<void> _updateShadowSource() async {
    if (_controller == null) return;

    await _controller!.removeLayer('shadow-layer');
    await _controller!.removeSource('shadow-source');

    await _addShadowSource();
    await _controller!.addRasterLayer(
      'shadow-source',
      'shadow-layer',
      const RasterLayerProperties(),
      minzoom: 17,
      belowLayerId: 'poi-circle-layer',
    );
  }

  Future<void> _fetchAndUpdatePOIs() async {
    if (_controller == null) return;

    final bounds = await _controller!.getVisibleRegion();
    final viewModel = context.read<HomeViewModel>();

    await viewModel.fetchAndUpdatePOIs(
      south: bounds.southwest.latitude,
      west: bounds.southwest.longitude,
      north: bounds.northeast.latitude,
      east: bounds.northeast.longitude,
    );
    if (!mounted) return;

    final pointFeatures = viewModel.pois
        .whereType<PointPOI>()
        .map((poi) => poiToPointGeoJsonFeature(poi, viewModel.shades[poi.id]))
        .toList();

    final polygonFeatures = viewModel.pois
        .whereType<AreaPOI>()
        .map((poi) => poiToPolygonGeoJsonFeature(poi, viewModel.shades[poi.id]))
        .toList();

    await _controller?.setGeoJsonSource(pointPOISourceId, {
      'type': 'FeatureCollection',
      'features': pointFeatures,
    });

    await _controller?.setGeoJsonSource(areaPOISourceId, {
      'type': 'FeatureCollection',
      'features': polygonFeatures,
    });
  }

  void _onFeatureTapped(
    Point<double> point,
    LatLng coordinates,
    String id,
    String layerId,
    Annotation? annotation,
  ) {
    context.read<HomeViewModel>().selectPoi(id);
  }
}
