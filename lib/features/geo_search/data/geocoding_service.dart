import 'package:flutter_test_project/types/lat_lon.dart';
import 'package:flutter_test_project/types/result.dart';
import '../model/search_result.dart';

abstract class GeocodingService {
  Future<Result<List<SearchResult>>> search(String query, {LatLon? bias});
}