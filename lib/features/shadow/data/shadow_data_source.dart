abstract class ShadowDataSource {
  /// Returns true if in shade, false if in sun, null if unknown/unavailable.
  Future<bool?> isInShade({
    required double lat,
    required double lon,
    required DateTime dateTime,
  });

  /// Returns a tile URL template for a raster shadow layer, e.g.
  /// "https://host/shadows/{z}/{x}/{y}.png?datetime_str=...".
  String tileUrlTemplate(DateTime dateTime);
}