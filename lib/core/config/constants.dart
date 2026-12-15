import 'env.dart';

abstract final class AppConstants {
  static const int shadowTileSize = 256;

  static const String basemapTilesUrl =
      'assets/map_style.json';

  static const String userAgent = 'MyTestSunApp/1.0 567795@mail.muni.cz';

  static final double targetLat = Env.targetLat;
  static final double targetLon = Env.targetLon;
}