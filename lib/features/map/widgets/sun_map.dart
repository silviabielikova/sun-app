import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:provider/provider.dart';

import '../../../core/config/constants.dart';
import '../../poi/model/area_poi.dart';
import '../../poi/model/point_poi.dart';
import '../../poi/presentation/poi_geojson_mapper.dart';
import '../../poi/presentation/poi_type_visual.dart';
import '../providers/sun_map_provider.dart';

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
  Widget build(BuildContext context) {
    return MapLibreMap(
        initialCameraPosition: const CameraPosition(
          target: LatLng(49.1951, 16.606),
          zoom: 15,
        ),
        styleString: basemapTilesUrl,
      onMapCreated: (controller) {
        _controller = controller;
        _controller!.onFeatureTapped.add(_onFeatureTapped);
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
            _debounce = Timer(const Duration(milliseconds: 500), _fetchAndUpdatePOIs);
          }
        },
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller?.onFeatureTapped.remove(_onFeatureTapped);
    super.dispose();
  }

  Future<void> _registerPoiIcons() async {
    for (final visual in poiTypeVisuals.values) {
      final bytes = await rootBundle.load(visual.iconAssetPath);
      await _controller?.addImage(visual.iconName, bytes.buffer.asUint8List());
    }
  }

  Future<void> _addSources() async {
    await _addPOISource();
    await _addPolygonSource();
  }

  Future<void> _addPolygonSource() async {
    await _controller?.addSource(
      'poi-polygon-source',
      GeojsonSourceProperties(
        data: <String, dynamic>{
          'type': 'FeatureCollection',
          'features': <dynamic>[],
        },
      ),
    );
  }

  Future<void> _addPOISource() async {
    await _controller?.addSource(
        'poi-source',
        GeojsonSourceProperties(
          data: <String, dynamic>{
            'type': 'FeatureCollection',
            'features': <dynamic>[],
          },
        )
    );
  }

  Future<void> _addLayers() async {
    await _addShadowLayer();
    await _addPolygonLayer();
    await _addPOILayers();
  }

  Future<void> _addPolygonLayer() async {
    await _controller?.addFillLayer(
      'poi-polygon-source',
      'poi-polygon-layer',
      FillLayerProperties(
        fillColor: ['get', 'color'],
        fillOpacity: 0.2,
        fillOutlineColor: ['get', 'color'],
      ),
      minzoom: 14,
    );
  }

  Future<void> _addPOILayers() async {
    // background circle
    await _controller?.addLayer(
        'poi-source',
        'poi-circle-layer',
        CircleLayerProperties(
          circleRadius: 14,
          circleColor: ['get', 'color'],
          circleStrokeColor: '#ffffff',
          circleStrokeWidth: 2
        ),
        minzoom: 18
    );

    // category icon on top of the circle
    await _controller?.addLayer(
      'poi-source',
      'poi-icon-layer',
      SymbolLayerProperties(
        iconImage: ['get', 'icon'],
        iconSize: 1,
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
      ),
      minzoom: 18
    );

    // label below marker
    await _controller?.addLayer(
      'poi-source',
      'poi-label-layer',
      SymbolLayerProperties(
        textField: ['get', 'name'],
        textSize: 12,
        textOffset: [0, 1.6],
        textAnchor: 'top',
        textOptional: true,
        textFont: ['Noto Sans Regular'],
        textColor: '#333333',
        textHaloColor: '#ffffff',
        textHaloWidth: 1.5,
      ),
      minzoom: 18
    );
  }

  Future<void> _addShadowLayer() async {
    final provider = context.read<SunMapProvider>();
    await _controller!.addSource(
      'shadow-source',
      RasterSourceProperties(
        tiles: [provider.shadowTileUrlTemplate()],
        tileSize: shadowTileSize.toDouble(),
      ),
    );
    await _controller!.addRasterLayer(
      'shadow-source',
      'shadow-layer',
      const RasterLayerProperties(),
      minzoom: 17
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
    );

    final pointFeatures = provider.pois
        .whereType<PointPOI>()
        .map((poi) => poiToPointGeoJsonFeature(poi))
        .toList();

    final polygonFeatures = provider.pois
        .whereType<AreaPOI>()
        .map((poi) => poiToPolygonGeoJsonFeature(poi))
        .whereType<Map<String, dynamic>>()
        .toList();

    await _controller?.setGeoJsonSource(
      'poi-source',
      {'type': 'FeatureCollection', 'features': pointFeatures},
    );

    await _controller?.setGeoJsonSource(
      'poi-polygon-source',
      {'type': 'FeatureCollection', 'features': polygonFeatures},
    );
  }

  void _onFeatureTapped(Point<double> point, LatLng coordinates, String id, String layerId, Annotation? annotation) async {
    final provider = context.read<SunMapProvider>();
    final poi = provider.pois.firstWhere((p) => p.id == id);
    print({poi.id, poi.name, poi.type});
  }
}