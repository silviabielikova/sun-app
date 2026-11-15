import '../area/area_poi.dart';
import '../extensions/poi_geojson.dart';

extension AreaPoiGeoJson on AreaPOI {
  Map<String, dynamic>? get polygonGeometry {
    final polygon = this.polygon;
    if (polygon == null || polygon.isEmpty) return null;

    return {
      'type': 'Polygon',
      'coordinates': [
        polygon.map((ll) => [ll.longitude, ll.latitude]).toList(),
      ],
    };
  }

  Map<String, dynamic>? toPolygonFeature() {
    final geometry = polygonGeometry;
    if (geometry == null) return null;
    return geoJsonFeature(id: id, geometry: geometry);
  }
}