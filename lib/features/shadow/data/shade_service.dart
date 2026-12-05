import 'package:flutter_test_project/types/lat_lon.dart';
import 'package:flutter_test_project/types/result.dart';

abstract class ShadeService {
  /// Ok(true) if in shade, Ok(false) if in sun
  /// Error if it could not be determined (network, server error, no value)
  Future<Result<bool>> isInShade({
    required LatLon position,
    required DateTime dateTime,
  });

  Future<Result<List<bool?>>> isInShadeBatch({
    required List<LatLon> positions,
    required DateTime dateTime,
  });

  Future<Result<double>> getPolygonShade({
    required List<LatLon> polygon,
    required DateTime dateTime,
  });

  /// Returns a tile URL template for a raster shadow layer, e.g.
  /// "https://host/shadows/{z}/{x}/{y}.png?datetime_str=...".
  String tileUrlTemplate(DateTime dateTime);
}
