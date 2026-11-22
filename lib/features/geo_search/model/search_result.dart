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

  bool isSamePlaceAs({
    required LatLon position,
    String? name,
    double closeMeters = 15,
    double nearMeters = 100,
  }) {
    final distance = this.position.distanceTo(position);

    if (distance <= closeMeters) return true;
    if (distance > nearMeters) return false;

    if (name != null) {
      final a = title;
      final b = name;
      return a.isNotEmpty && b.isNotEmpty && (a.contains(b) || b.contains(a));
    }

    return false;
  }

  @override
  String toString() {
    return 'SearchResult{title: $title, subtitle: $subtitle, position: $position}';
  }
}