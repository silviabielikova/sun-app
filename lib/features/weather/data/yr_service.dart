import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../../types/result.dart';
import '../../../core/config/constants.dart';

class YrResponse {
  const YrResponse({this.json, this.expires, this.lastModified});

  final Map<String, dynamic>? json;
  final String? expires;
  final String? lastModified;
}

class YrService {
  YrService({
    this.userAgent = AppConstants.userAgent,
    http.Client? client,
    this.baseUrl = 'https://api.met.no/weatherapi/locationforecast/2.0/compact',
  }) : _client = client ?? http.Client();

  final String userAgent;
  final String baseUrl;
  final http.Client _client;

  Future<Result<YrResponse>> fetchForecast({
    required double lat,
    required double lon,
    String? ifModifiedSince,
  }) async {
    final uri = Uri.parse(baseUrl).replace(
      queryParameters: {
        'lat': lat.toStringAsFixed(4),
        'lon': lon.toStringAsFixed(4),
      },
    );

    try {
      final response = await _client
          .get(
            uri,
            headers: {
              'User-Agent': userAgent,
              'If-Modified-Since': ?ifModifiedSince,
            },
          )
          .timeout(const Duration(seconds: 15));

      final expires = response.headers['expires'];
      final lastModified = response.headers['last-modified'];

      if (response.statusCode == 304) {
        return Result.ok(
          YrResponse(expires: expires, lastModified: lastModified),
        );
      }
      if (response.statusCode != 200) {
        return Result.error(Exception('Yr returned ${response.statusCode}'));
      }

      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return Result.ok(
        YrResponse(json: json, expires: expires, lastModified: lastModified),
      );
    } on Exception catch (e) {
      return Result.error(e);
    }
  }

  void close() => _client.close();
}
