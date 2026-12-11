import 'package:sun_app/types/lat_lon.dart';
import 'package:sun_app/types/result.dart';
import '../model/search_result.dart';

abstract class GeocodingService {
  Future<Result<List<SearchResult>>> search(String query, {LatLon? bias});
}