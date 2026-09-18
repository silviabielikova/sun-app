import 'dart:convert';
import 'package:flutter_test_project/types/lat_lon.dart';
import 'package:flutter_test_project/types/result.dart';
import 'package:http/http.dart' as http;

import 'shade_service.dart';

class MyShadeService implements ShadeService {
  MyShadeService({required this.baseUrl});

  final String baseUrl;

  @override
  Future<Result<bool>> isInShade({
    required LatLon position,
    required DateTime dateTime,
  }) async {
    try {
      final uri = Uri.parse('${baseUrl}isInShade').replace(
        queryParameters: {
          'lat': position.latitude.toString(),
          'lon': position.longitude.toString(),
          'datetime_str': dateTime.toIso8601String(),
        },
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) {
        return Result.error(Exception('Shade server returned ${response.statusCode}'));
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final shade = data['shade'] as bool?;
      if (shade == null) {
        return Result.error(Exception('Shade server returned no shade value'));
      }
      return Result.ok(shade);
    } catch (e) {
      // Catch-all (as before): also covers cast errors on unexpected JSON.
      return Result.error(e is Exception ? e : Exception('$e'));
    }
  }

  @override
  String tileUrlTemplate(DateTime dateTime) {
    return '${baseUrl}shadows/{z}/{x}/{y}.png?datetime_str=${dateTime.toIso8601String()}';
  }
}