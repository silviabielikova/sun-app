import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_overpass/flutter_overpass.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:maplibre/maplibre.dart';

import 'constants.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Map Demo',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.green)),
      home: MapScreen(),
    );
  }
}

class MapScreen extends StatefulWidget {
  MapScreen({super.key});
  final flutterOverpass = FlutterOverpass();
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  MapController? _controller;
  bool _layersReady = false;
  bool _initialLoadDone = false;
  Timer? _debounce;
  final DateTime _selectedTime = DateTime(2026, 8, 8, 14);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MapLibreMap(
        options: MapOptions(
            initCenter: Geographic(lon: 16.606, lat: 49.1951),
            initZoom: 14,
            initStyle: basemapTilesUrl
        ),
        onMapCreated: (controller) {
          _controller = controller;
        },
        onStyleLoaded: (style) async {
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
      ),
    );
  }

  String _currentDatetimeStr() {
    return _selectedTime.toIso8601String();
  }

  Future<void> _addLayers() async {
    await _addShadowLayer();
    await addPOILayer();
  }

  Future<void> addPOILayer() async {
    await _controller?.style?.addSource(
      GeoJsonSource(
        id: 'poi-source',
        data: '{"type":"FeatureCollection","features":[]}',
      ),
    );

    await _controller?.style?.addLayer(
      CircleStyleLayer(
        id: 'poi-layer',
        sourceId: 'poi-source',
        minZoom: 17,
        paint: {
          'circle-radius': 6,
          'circle-color': ['get', 'color'],
          'circle-stroke-color': '#ffffff',
          'circle-stroke-width': 1.5,
        },
      ),
    );

    await _controller?.style?.addLayer(
      SymbolStyleLayer(
        id: 'poi-label-layer',
        sourceId: 'poi-source',
        minZoom: 17,
        layout: {
          'text-field': ['get', 'name'],
          'text-size': 12,
          'text-offset': [0, 1.2],
          'text-anchor': 'top',
          'text-optional': true,
          'text-font': ['Noto Sans Regular']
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
    await _controller?.style?.addSource(
      RasterSource(
        id: 'shadow-source',
        tiles: ['${shadowServerBaseUrl}shadows/{z}/{x}/{y}.png?datetime_str=${_currentDatetimeStr()}'],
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
    final boundingBox = '${region.latitudeSouth},${region.longitudeWest},${region.latitudeNorth},${region.longitudeEast}';

    final query = '[out:json][timeout:25];'
        '('
        '  node["amenity"~"restaurant|cafe|bar|fast_food"]($boundingBox);'
        '  node["leisure"~"park|garden"]($boundingBox);'
        '  way["leisure"~"park|garden"]($boundingBox);'
        ');'
        'out tags center qt;';

    List<dynamic>? elements;

    final url = overpassApiUrl;
    try {
      debugPrint('Trying $url...');
      final response = await http.post(
        Uri.parse(url),
        body: {'data': query},
      ).timeout(const Duration(seconds: 15));

      debugPrint('Response ${response.statusCode} from $url');

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      elements = data['elements'] as List;
      debugPrint('Got ${elements.length} elements');
    } catch (e) {
      debugPrint('$url failed: $e');
    }

    if (elements == null) {
      debugPrint('Overpass endpoint failed');
      return;
    }

    final features = <Map<String, dynamic>>[];
    for (final element in elements) {
      final lat = (element['lat'] ?? element['center']?['lat'])?.toDouble();
      final lon = (element['lon'] ?? element['center']?['lon'])?.toDouble();
      if (lat == null || lon == null) continue;

      final tags = element['tags'] as Map<String, dynamic>? ?? {};
      final shade = await _isInShade(lat, lon);
      // final shade = null;

      features.add({
        'type': 'Feature',
        'geometry': {'type': 'Point', 'coordinates': [lon, lat]},
        'properties': {
          'name': tags['name'] ?? 'Unknown',
          'type': tags['amenity'] ?? tags['leisure'] ?? '',
          'color': shade == null
              ? '#888888'   // grey = outside DSM coverage
              : shade
              ? '#4A90D9'  // blue = in shade
              : '#F5A623', // orange = in sun
        },
      });
    }

    await _controller?.style?.updateGeoJsonSource(
      id: 'poi-source',
      data: jsonEncode({'type': 'FeatureCollection', 'features': features}),
    );
  }

  Future<bool?> _isInShade(double lat, double lon) async {
    try {
      final uri = Uri.parse('${shadowServerBaseUrl}isInShade').replace(
        queryParameters: {
          'lat': lat.toString(),
          'lon': lon.toString(),
          'datetime_str': _currentDatetimeStr(),
        },
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['shade'] as bool?;
    } catch (e) {
      debugPrint('isInShade failed: $e');
      return null;
    }
  }
}
