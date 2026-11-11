import 'dart:convert';
import 'package:flutter_test_project/core/config/constants.dart';
import 'package:flutter_test_project/types/lat_lon.dart';
import 'package:flutter_test_project/types/result.dart';
import 'package:http/http.dart' as http;

import '../model/search_result.dart';
import 'geocoding_service.dart';

const int _minQueryLength = 3;
const int _resultLimit = 6;
const int _requestTimeoutDuration = 10;

class PhotonGeocodingService implements GeocodingService {
  PhotonGeocodingService({required this.baseUrl});

  final String baseUrl;

  @override
  Future<Result<List<SearchResult>>> search(
    String query, {
    LatLon? bias,
  }) async {
    if (query.trim().length < _minQueryLength) return const Result.ok([]);

    try {
      final uri = Uri.parse('${baseUrl}api/').replace(
        queryParameters: {
          'q': query,
          'limit': _resultLimit.toString(),
          if (bias != null) 'lat': bias.latitude.toString(),
          if (bias != null) 'lon': bias.longitude.toString(),
        },
      );
      final response = await http
          .get(uri, headers: {'User-Agent': AppConstants.userAgent})
          .timeout(const Duration(seconds: _requestTimeoutDuration));
      if (response.statusCode != 200) {
        return Result.error(
          Exception('Geocoder returned ${response.statusCode}'),
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final features = data['features'] as List;
      final results = features.map((f) {
        final properties = f['properties'] as Map<String, dynamic>;
        final coords = f['geometry']['coordinates'] as List;
        final subtitle = [
          properties['street'],
          properties['city'],
          properties['country'],
        ].whereType<String>().join(', ');
        return SearchResult(
          title: (properties['name'] as String?) ?? subtitle,
          subtitle: subtitle,
          // [lon, lat] in GeoJSON
          position: LatLon(
            (coords[1] as num).toDouble(),
            (coords[0] as num).toDouble(),
          ),
        );
      }).toList();

      return Result.ok(results);
    } catch (e) {
      return Result.error(e is Exception ? e : Exception('$e'));
    }
  }
}
