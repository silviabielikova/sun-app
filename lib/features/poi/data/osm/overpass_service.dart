import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../../types/result.dart';

class OverpassService {
  OverpassService({required this.apiUrl});

  final String apiUrl;

  Future<Result<List<Map<String, dynamic>>>> execute(String query) async {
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
