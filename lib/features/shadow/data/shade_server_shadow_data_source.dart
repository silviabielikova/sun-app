import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'shadow_data_source.dart';

class HttpShadowDataSource implements ShadowDataSource {
  HttpShadowDataSource({required this.baseUrl});

  final String baseUrl;

  @override
  Future<bool?> isInShade({
    required double lat,
    required double lon,
    required DateTime dateTime,
  }) async {
    try {
      final uri = Uri.parse('${baseUrl}isInShade').replace(
        queryParameters: {
          'lat': lat.toString(),
          'lon': lon.toString(),
          'datetime_str': dateTime.toIso8601String(),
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

  @override
  String tileUrlTemplate(DateTime dateTime) {
    return '${baseUrl}shadows/{z}/{x}/{y}.png?datetime_str=${dateTime.toIso8601String()}';
  }
}