import '../../../core/theme/feature_colors.dart';
import '../../poi/model/area/area_poi.dart';
import '../model/poi_with_status.dart';
import '../../poi/ui/poi_type_visual.dart';

({List<Map<String, dynamic>> points, List<Map<String, dynamic>> polygons})
poisToGeoJsonFeatures(List<PoiWithStatus> items) {
  final points = <Map<String, dynamic>>[];
  final polygons = <Map<String, dynamic>>[];

  for (final item in items) {
    points.add(_pointFeature(item));

    final poi = item.poi;
    if (poi is AreaPOI) {
      final feature = _polygonFeature(poi, item);
      if (feature != null) polygons.add(feature);
    }
  }

  return (points: points, polygons: polygons);
}

Map<String, dynamic> _pointFeature(PoiWithStatus item) {
  final poi = item.poi;

  final visual = POITypeIcons[poi.type]!;
  return {
    'type': 'Feature',
    'id': poi.id,
    'geometry': {
      'type': 'Point',
      'coordinates': [poi.position.longitude, poi.position.latitude],
    },
    'properties': {
      'name': poi.name,
      'icon': visual.iconName,
      'color': _shadeColor(item.isInShade),
      'outline': _outlineFavourite(item.isFavourite),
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
    'properties': {'color': _shadeColor(item.isInShade)},
  };
}

String _shadeColor(bool? inShade) {
  final colors = FeatureColors.standard;
  if (inShade == null) return colors.unknown.toMapHex();
  return (inShade ? colors.shade : colors.sun).toMapHex();
}

String _outlineFavourite(bool isFavourite) {
  final colors = FeatureColors.standard;
  return isFavourite
      ? colors.favourite.toMapHex()
      : colors.markerOutline.toMapHex();
}
