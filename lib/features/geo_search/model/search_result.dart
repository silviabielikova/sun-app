import 'package:flutter_test_project/types/lat_lon.dart';

class SearchResult {
  final String title;
  final String subtitle;
  final LatLon position;

  const SearchResult({
    required this.title,
    required this.subtitle,
    required this.position,
  });
}