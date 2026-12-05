import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_test_project/types/lat_lon.dart';
import 'package:flutter_test_project/types/result.dart';
import 'package:http/http.dart' as http;

import 'shade_service.dart';

class MyShadeService implements ShadeService {
  MyShadeService({required this.baseUrl, required this.client});

  final String baseUrl;
  final http.Client client;

  static const _chunkSize = 500;

  @override
  Future<Result<bool>> isInShade({
    required LatLon position,
    required DateTime dateTime,
  }) async {
    try {
      final uri = Uri.parse('${baseUrl}shade').replace(
        queryParameters: {
          'lat': position.latitude.toString(),
          'lon': position.longitude.toString(),
          'datetime': dateTime.toIso8601String(),
        },
      );
      final response = await client
          .get(uri)
          .timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        return Result.error(
          Exception('Shade server returned ${response.statusCode}'),
        );
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final shade = data['shade'] as bool?;
      if (shade == null) {
        return Result.error(Exception('Shade server returned no shade value'));
      }
      return Result.ok(shade);
    } catch (e) {
      debugPrint(e.toString());
      return Result.error(e is Exception ? e : Exception('$e'));
    }
  }

  @override
  Future<Result<List<bool?>>> isInShadeBatch({
    required List<LatLon> positions,
    required DateTime dateTime,
  }) async {
    try {
      final all = <bool?>[];
      for (var i = 0; i < positions.length; i += _chunkSize) {
        final chunk = positions.sublist(
          i,
          min(i + _chunkSize, positions.length),
        );
        all.addAll(await _postChunk(chunk, dateTime));
      }
      return Result.ok(all);
    } catch (e) {
      debugPrint('shade batch failed: $e');
      return Result.error(e is Exception ? e : Exception('$e'));
    }
  }

  Future<List<bool?>> _postChunk(List<LatLon> chunk, DateTime dateTime) async {
    final response = await client
        .post(
          Uri.parse('${baseUrl}shade/batch'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'datetime': dateTime.toIso8601String(),
            'points': [
              for (final p in chunk) [p.latitude, p.longitude],
            ],
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Shade server returned ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final results = (data['results'] as List).cast<bool?>();
    if (results.length != chunk.length) {
      throw Exception(
        'Shade server returned ${results.length} results for ${chunk.length} points',
      );
    }
    return results;
  }

  @override
  Future<Result<double>> getPolygonShade({
    required List<LatLon> polygon,
    required DateTime dateTime,
  }) async {
    try {
      final response = await client
          .post(
            Uri.parse('${baseUrl}shade/polygon'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'datetime': dateTime.toIso8601String(),
              'polygon': [
                for (final p in polygon) [p.latitude, p.longitude],
              ],
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        return Result.error(
          Exception('Shade server returned ${response.statusCode}'),
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final shadeFraction = (data['shade_fraction'] as num?)?.toDouble();
      if (shadeFraction == null) {
        return Result.error(
          Exception('Shade server returned no shade_fraction value'),
        );
      }
      return Result.ok(shadeFraction);
    } catch (e) {
      debugPrint('polygon shade failed: $e');
      return Result.error(e is Exception ? e : Exception('$e'));
    }
  }

  @override
  String tileUrlTemplate(DateTime dateTime) {
    return '${baseUrl}tiles/{z}/{x}/{y}.png?datetime=${dateTime.toIso8601String()}';
  }
}
