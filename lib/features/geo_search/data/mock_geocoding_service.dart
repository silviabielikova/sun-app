import '../../../types/lat_lon.dart';
import '../../../types/result.dart';
import '../model/search_result.dart';
import 'geocoding_service.dart';

const int _minQueryLength = 3;

class MockGeocodingService implements GeocodingService {
  MockGeocodingService({
    this.latency = const Duration(milliseconds: 300),
    this.failNext = false,
  });

  final Duration latency;

  bool failNext;

  static final List<SearchResult> _places = [
    SearchResult(
      title: 'Kimono Café',
      subtitle: 'Brno, Czechia',
      position: LatLon(49.1975, 16.6082),
    ),
    SearchResult(
      title: 'Lužánky Park',
      subtitle: 'Brno, Czechia',
      position: LatLon(49.2063, 16.6112),
    ),
    SearchResult(
      title: 'Domovina Bistro',
      subtitle: 'Brno, Czechia',
      position: LatLon(49.2035, 16.6078),
    ),
    SearchResult(
      title: 'Moravské náměstí',
      subtitle: 'Brno, Czechia',
      position: LatLon(49.1996, 16.6081),
    ),
    SearchResult(
      title: 'Kyno Bistro',
      subtitle: 'Brno, Czechia',
      position: LatLon(49.2012, 16.6049),
    ),
    SearchResult(
      title: 'Villa Tugendhat',
      subtitle: 'Černopolní, Brno, Czechia',
      position: LatLon(49.2088, 16.6174),
    ),
  ];

  @override
  Future<Result<List<SearchResult>>> search(
      String query, {
        LatLon? bias,
      }) async {
    if (query.trim().length < _minQueryLength) return const Result.ok([]);

    await Future<void>.delayed(latency);

    if (failNext) {
      failNext = false;
      return Result.error(Exception('Mock geocoder failure'));
    }

    return Result.ok(List.of(_places));
  }
}