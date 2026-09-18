import 'dart:convert';
import 'package:http/http.dart' as http;

import '../model/poi.dart';
import '../model/point/restaurant_poi.dart';
import '../model/area/park_poi.dart';
import 'poi_data_source.dart';

class OverpassPoiDataSource implements PoiDataSource {
  OverpassPoiDataSource({required this.apiUrl});

  final String apiUrl;

  @override
  Future<List<POI>> fetchPois({
    required double south,
    required double west,
    required double north,
    required double east,
  }) async {
    final boundingBox = '$south,$west,$north,$east';

    // TODO: rewrite query or split into two (center and geom do not work together as intended – centers aren't returned for ways)
    // nodes: use [out center] — gives lat/lon directly or centroid for ways
    // ways: use [out geom] — gives polygon coordinates
    final query = '[out:json][timeout:25];'
        '('
        '  node["amenity"~"restaurant|cafe|bar|pub|fast_food"]($boundingBox);'
        '  way["amenity"~"restaurant|cafe|bar|pub|fast_food"]($boundingBox);'
        '  node["leisure"~"park|garden"]($boundingBox);'
        '  way["leisure"~"park|garden"]($boundingBox);'
        ');'
        'out tags center geom qt;';

    final response = await http.post(
      Uri.parse(apiUrl),
      body: {'data': query},
    ).timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final elements = data['elements'] as List;

    return elements
        .map((e) => _buildPoi(e as Map<String, dynamic>))
        .whereType<POI>()
        .toList();
  }

  POI? _buildPoi(Map<String, dynamic> element) {
    final tags = element['tags'] as Map<String, dynamic>? ?? {};
    final tag = (tags['amenity'] ?? tags['leisure']) as String?;

    return switch (tag) {
      'restaurant' => RestaurantPOI.fromOverpassElement(element),
      'park'       => ParkPOI.fromOverpassElement(element),
      _            => null,
    };
  }
}