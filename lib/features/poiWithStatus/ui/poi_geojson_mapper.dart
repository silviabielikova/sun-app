import '../../../core/theme/map_feature_colors.dart';
import '../../poi/model/area/area_poi.dart';
import '../../poi/model/point/point_poi.dart';
import '../model/poi_with_status.dart';
import '../../poi/ui/poi_type_visual.dart';

({List<Map<String, dynamic>> points, List<Map<String, dynamic>> polygons})
poisToGeoJsonFeatures(List<PoiWithStatus> items) {
  final points = <Map<String, dynamic>>[];
  final polygons = <Map<String, dynamic>>[];

  for (final item in items) {
    final poi = item.poi;
    if (poi is PointPOI) {
      points.add(_pointFeature(poi, item));
    } else if (poi is AreaPOI) {
      final feature = _polygonFeature(poi, item);
      if (feature != null) polygons.add(feature);
    }
  }

  return (points: points, polygons: polygons);
}

Map<String, dynamic> _pointFeature(PointPOI poi, PoiWithStatus item) {
  final visual = POITypeIcons[poi.type]!;
  return {
    'type': 'Feature',
    'id': poi.id,
    'geometry': {
      'type': 'Point',
      'coordinates': [poi.coords.longitude, poi.coords.latitude],
    },
    'properties': {
      'name': poi.name,
      'icon': visual.iconName,
      'color': _shadeColor(item.isInShade),
      'favourite': item.isFavourite,
    },
  };
}

Map<String, dynamic>? _polygonFeature(AreaPOI poi, PoiWithStatus item) {
  final polygon = poi.polygon;
  if (polygon == null || polygon.isEmpty) return null;

  return {
    'type': 'Feature',
    'id': poi.id,
    'geometry': {
      'type': 'Polygon',
      'coordinates': [
        polygon.map((ll) => [ll.longitude, ll.latitude]).toList(),
      ],
    },
    'properties': {
      'color': _shadeColor(item.isInShade),
      'favourite': item.isFavourite,
    },
  };
}

String _shadeColor(bool? inShade) {
  final c = MapFeatureColors.standard;
  if (inShade == null) return c.unknown.toMapHex();
  return (inShade ? c.shade : c.sun).toMapHex();
}
