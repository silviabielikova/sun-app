import 'dart:convert';
import 'package:http/http.dart' as http;

import '../model/poi.dart';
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

    final query = '[out:json][timeout:25];'
        '('
        '  node["amenity"~"restaurant|cafe|bar|fast_food"]($boundingBox);'
        '  node["leisure"~"park|garden"]($boundingBox);'
        '  way["leisure"~"park|garden"]($boundingBox);'
        ');'
        'out tags center qt;';

    final response = await http.post(
      Uri.parse(apiUrl),
      body: {'data': query},
    ).timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final elements = data['elements'] as List;

    return elements
        .map((e) => POI.fromOverpassElement(e as Map<String, dynamic>))
        .whereType<POI>()
        .toList();
  }
}