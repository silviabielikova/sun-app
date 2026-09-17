import '../model/poi.dart';
import 'poi_type_visual.dart';

Map<String, dynamic> poiToGeoJsonFeature(POI poi) {
  final visual = poiTypeVisuals[poi.type]!;
  return {
    'type': 'Feature',
    'geometry': {'type': 'Point', 'coordinates': [poi.lon, poi.lat]},
    'properties': {
      'name': poi.name,
      'icon': visual.iconName,
      'color': _shadeColor(poi.inShade),
    },
    'id': poi.id
  };
}

String _shadeColor(bool? inShade) {
  if (inShade == null) return '#888888'; // grey = unknown / outside DSM coverage
  return inShade ? '#4A90D9' : '#F5A623'; // blue = shade, orange = sun
}