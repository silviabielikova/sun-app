import '../model/area/area_poi.dart';
import '../model/point/point_poi.dart';
import 'poi_type_visual.dart';

Map<String, dynamic> poiToPointGeoJsonFeature(PointPOI poi) {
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
      'color': _shadeColor(poi.inShade),
    },
  };
}

Map<String, dynamic>? poiToPolygonGeoJsonFeature(AreaPOI poi) {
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
    'properties': {'color': _shadeColor(poi.inShade)},
  };
}

String _shadeColor(bool? inShade) {
  if (inShade == null) {
    return '#888888'; // grey = unknown / outside DSM coverage
  }
  return inShade ? '#4A90D9' : '#F5A623'; // blue = shade, orange = sun
}
