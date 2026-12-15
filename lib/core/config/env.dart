import 'package:flutter/foundation.dart';

abstract final class Env {
  static const supabasePublishableKey =
  String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  static const _hostOverride = String.fromEnvironment('HOST');

  static final String host = _hostOverride.isNotEmpty
      ? _hostOverride
      : (defaultTargetPlatform == TargetPlatform.android
      ? '10.0.2.2'
      : '127.0.0.1');

  static final String supabaseUrl = 'http://$host:54321';
  static final String shadowServerBaseUrl = 'http://$host:8000/';
  static final String overpassApiUrl = 'http://$host:12345/api/interpreter';

  static final double targetLat =
      double.tryParse(const String.fromEnvironment('TARGET_LAT')) ?? 49.1951;
  static final double targetLon =
      double.tryParse(const String.fromEnvironment('TARGET_LON')) ?? 16.6068;
}