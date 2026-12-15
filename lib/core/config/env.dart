import 'package:flutter/foundation.dart';

abstract final class Env {
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static const _hostOverride = String.fromEnvironment('HOST');
  static final String host = _hostOverride.isNotEmpty
      ? _hostOverride
      : (defaultTargetPlatform == TargetPlatform.android
            ? '10.0.2.2'
            : '127.0.0.1');

  static const _supabaseUrlOverride = String.fromEnvironment('SUPABASE_URL');
  static final String supabaseUrl = _supabaseUrlOverride.isNotEmpty
      ? _supabaseUrlOverride
      : 'http://$host:54321';

  static const _shadowUrlOverride = String.fromEnvironment('SHADOW_SERVER_URL');
  static final String shadowServerBaseUrl = _shadowUrlOverride.isNotEmpty
      ? _shadowUrlOverride
      : 'http://$host:8000/';

  static const _overpassUrlOverride = String.fromEnvironment(
    'OVERPASS_API_URL',
  );
  static final String overpassApiUrl = _overpassUrlOverride.isNotEmpty
      ? _overpassUrlOverride
      : 'http://$host:12345/api/interpreter';

  static final _basemapStyleOverride = String.fromEnvironment(
    'BASEMAP_STYLE_URL',
  );
  static final String basemapStyleUrl = _basemapStyleOverride.isNotEmpty
      ? _basemapStyleOverride
      : 'assets/map_style.json';

  static final double targetLat =
      double.tryParse(const String.fromEnvironment('TARGET_LAT')) ?? 49.1951;
  static final double targetLon =
      double.tryParse(const String.fromEnvironment('TARGET_LON')) ?? 16.6068;
}
