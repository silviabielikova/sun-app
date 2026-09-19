import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../types/result.dart';

class OverpassService {
  OverpassService({required this.apiUrl});

  final String apiUrl;

  Future<Result<List<Map<String, dynamic>>>> fetchElements({
    required double south,
    required double west,
    required double north,
    required double east,
  }) async {
    final boundingBox = '$south,$west,$north,$east';

    final query =
        '[out:json][timeout:25];'
        '('
        '  node["amenity"~"restaurant|cafe|bar|pub|fast_food"]($boundingBox);'
        '  way["amenity"~"restaurant|cafe|bar|pub|fast_food"]($boundingBox);'
        '  node["leisure"~"park|garden"]($boundingBox);'
        '  way["leisure"~"park|garden"]($boundingBox);'
        ');'
        'out tags center geom qt;';

    try {
      final response = await http
          .post(Uri.parse(apiUrl), body: {'data': query})
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        return Result.error(
          Exception('Overpass returned ${response.statusCode}'),
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final elements = (data['elements'] as List).cast<Map<String, dynamic>>();
      return Result.ok(elements);
    } on Exception catch (e) {
      return Result.error(e);
    }
  }
}
