import '../model/poi.dart';

abstract class PoiDataSource {
  Future<List<POI>> fetchPois({
    required double south,
    required double west,
    required double north,
    required double east,
  });
}