import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:provider/provider.dart';

import '../../../core/config/constants.dart';
import '../../poi/model/area/area_poi.dart';
import '../../poi/model/point/point_poi.dart';
import '../../poi/presentation/poi_detail_factory.dart';
import '../../poi/presentation/poi_geojson_mapper.dart';
import '../../poi/presentation/poi_type_visual.dart';
import '../providers/sun_map_provider.dart';
import 'map_controls_overlay.dart';

const pointPOISourceId = 'poi-source';
const areaPOISourceId = 'poi-polygon-source';

enum FilterControlType { search, filter, timePicker }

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
  FilterControlType? chosenFilterControl;
  TimeOfDay selectedTime = TimeOfDay(hour: 11, minute: 0);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MapLibreMap(
          initialCameraPosition: const CameraPosition(
            target: LatLng(49.1951, 16.606),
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
          MapControlsOverlay(
            controller: _controller!,
            chosenFilterControl: chosenFilterControl,
            onSearchPressed: () => setState(() {
              chosenFilterControl = FilterControlType.search;
            }),
            onFilterPressed: () => setState(() {
              chosenFilterControl = FilterControlType.filter;
            }),
            onTimePressed: () => setState(() {
              chosenFilterControl = FilterControlType.timePicker;
            }),
            selectedTime: selectedTime,
            onTimeChanged: (newTime) async {
              setState(() {
                chosenFilterControl = FilterControlType.timePicker;
                selectedTime = newTime;
              });
              print(selectedTime.toString());
              await _updateShadowSource();
              await _fetchAndUpdatePOIs();
            },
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

  Future<void> _addShadowLayer() async {
    final provider = context.read<SunMapProvider>();
    await _controller!.addSource(
      'shadow-source',
      RasterSourceProperties(
        tiles: [provider.shadeTileUrlTemplate(DateTime(2026, 9, 30, selectedTime.hour, selectedTime.minute))],
        tileSize: shadowTileSize.toDouble(),
      ),
    );
    await _controller!.addRasterLayer(
      'shadow-source',
      'shadow-layer',
      const RasterLayerProperties(),
      minzoom: 17,
    );
  }

  Future<void> _fetchAndUpdatePOIs() async {
    if (_controller == null) return;

    final bounds = await _controller!.getVisibleRegion();
    final provider = context.read<SunMapProvider>();

    await provider.fetchAndUpdatePOIs(
      south: bounds.southwest.latitude,
      west: bounds.southwest.longitude,
      north: bounds.northeast.latitude,
      east: bounds.northeast.longitude,
      datetime: DateTime(2026, 9, 30, selectedTime.hour, selectedTime.minute),
    );

    final pointFeatures = provider.pois
        .whereType<PointPOI>()
        .map((poi) => poiToPointGeoJsonFeature(poi, provider.shades[poi.id]))
        .toList();

    final polygonFeatures = provider.pois
        .whereType<AreaPOI>()
        .map((poi) => poiToPolygonGeoJsonFeature(poi, provider.shades[poi.id]))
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

  Future<void> _updateShadowSource() async {
    if (_controller == null) return;

    await _controller!.removeLayer('shadow-layer');
    await _controller!.removeSource('shadow-source');

    final provider = context.read<SunMapProvider>();
    await _controller!.addSource(
      'shadow-source',
      RasterSourceProperties(
        tiles: [provider.shadeTileUrlTemplate(DateTime(2026, 9, 30, selectedTime.hour, selectedTime.minute))],
        tileSize: shadowTileSize.toDouble(),
      ),
    );
    await _controller!.addRasterLayer(
      'shadow-source',
      'shadow-layer',
      const RasterLayerProperties(),
      minzoom: 17,
      belowLayerId: 'poi-circle-layer',
    );
  }

  void _onFeatureTapped(
    Point<double> point,
    LatLng coordinates,
    String id,
    String layerId,
    Annotation? annotation,
  ) async {
    final provider = context.read<SunMapProvider>();
    final poi = provider.pois.firstWhere((p) => p.id == id);
    showModalBottomSheet(
      context: context,
      builder: (context) => buildPoiDetail(poi),
    );
  }
}
