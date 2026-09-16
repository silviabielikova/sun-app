import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:maplibre/maplibre.dart';
import 'package:provider/provider.dart';

import '../../../core/config/constants.dart';
import '../../poi/presentation/poi_geojson_mapper.dart';
import '../../poi/presentation/poi_type_visual.dart';
import '../providers/sun_map_provider.dart';

class SunMap extends StatefulWidget {
  const SunMap({super.key});

  @override
  State<SunMap> createState() => _SunMapState();
}

class _SunMapState extends State<SunMap> {
  MapController? _controller;
  bool _layersReady = false;
  bool _initialLoadDone = false;
  Timer? _debounce;

  @override
  Widget build(BuildContext context) {
    return MapLibreMap(
        options: MapOptions(
            initCenter: Geographic(lon: 16.606, lat: 49.1951),
            initZoom: 14,
            initStyle: basemapTilesUrl
        ),
        onMapCreated: (controller) {
          _controller = controller;
        },
        onStyleLoaded: (style) async {
          await _registerPoiIcons();
          await _addLayers();
          _layersReady = true;
          await _fetchAndUpdatePOIs();
          _initialLoadDone = true;
        },
        onEvent: (event) async {
          if (event case MapEventCameraIdle()) {
            if (_layersReady && _initialLoadDone) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 500), _fetchAndUpdatePOIs);
            }
          }
        }
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _registerPoiIcons() async {
    for (final visual in poiTypeVisuals.values) {
      final bytes = await rootBundle.load(visual.iconAssetPath);
      await _controller?.style?.addImage(visual.iconName, bytes.buffer.asUint8List());
    }
  }

  Future<void> _addLayers() async {
    await _addShadowLayer();
    await _addPOILayer();
  }

  Future<void> _addPOILayer() async {
    await _controller?.style?.addSource(
      GeoJsonSource(
        id: 'poi-source',
        data: '{"type":"FeatureCollection","features":[]}',
      ),
    );

    // 1. background circle
    await _controller?.style?.addLayer(
      CircleStyleLayer(
        id: 'poi-circle-layer',
        sourceId: 'poi-source',
        minZoom: 17,
        paint: {
          'circle-radius': 14,
          'circle-color': ['get', 'color'],
          'circle-stroke-color': '#ffffff',
          'circle-stroke-width': 2,
        },
      ),
    );

    // 2. category icon on top of the circle
    await _controller?.style?.addLayer(
      SymbolStyleLayer(
        id: 'poi-icon-layer',
        sourceId: 'poi-source',
        minZoom: 17,
        layout: {
          'icon-image': ['get', 'icon'],
          'icon-size': 0.5,
          'icon-allow-overlap': true,
          'icon-ignore-placement': true,
        },
      ),
    );

    // 3. label below marker
    await _controller?.style?.addLayer(
      SymbolStyleLayer(
        id: 'poi-label-layer',
        sourceId: 'poi-source',
        minZoom: 17,
        layout: {
          'text-field': ['get', 'name'],
          'text-size': 12,
          'text-offset': [0, 1.6],
          'text-anchor': 'top',
          'text-optional': true,
          'text-font': ['Noto Sans Regular'],
        },
        paint: {
          'text-color': '#333333',
          'text-halo-color': '#ffffff',
          'text-halo-width': 1.5,
        },
      ),
    );
  }

  Future<void> _addShadowLayer() async {
    final provider = context.read<SunMapProvider>();

    await _controller?.style?.addSource(
      RasterSource(
          id: 'shadow-source',
          tiles: [provider.shadowTileUrlTemplate()],
          tileSize: shadowTileSize,
          minZoom: 12
      ),
    );

    await _controller?.style?.addLayer(
      RasterStyleLayer(
        id: 'shadow-layer',
        sourceId: 'shadow-source',
      ),
    );
  }

  Future<void> _fetchAndUpdatePOIs() async {
    if (_controller == null) return;

    final region = _controller!.getVisibleRegion();
    final provider = context.read<SunMapProvider>();

    await provider.fetchAndUpdatePOIs(
      south: region.latitudeSouth,
      west: region.longitudeWest,
      north: region.latitudeNorth,
      east: region.longitudeEast,
    );

    final features = provider.pois
        .map((poi) => poiToGeoJsonFeature(poi))
        .toList();

    await _controller?.style?.updateGeoJsonSource(
      id: 'poi-source',
      data: jsonEncode({'type': 'FeatureCollection', 'features': features}),
    );
  }
}