import '../../../poi/model/area/area_poi.dart';
import '../../../poi/model/area/area_poi_geojson.dart';
import '../../../poi/model/extensions/poi_geojson.dart';
import '../poi_with_status.dart';

extension PoiWithStatusGeoJson on PoiWithStatus {
  Map<String, dynamic> toPointFeature() => geoJsonFeature(
    id: poi.id,
    geometry: poi.pointGeometry,
    properties: {...poi.geoJsonProperties, ..._statusProperties},
  );

  Map<String, dynamic>? toPolygonFeature() {
    final poi = this.poi;
    if (poi is! AreaPOI) return null;

    final geometry = poi.polygonGeometry;
    if (geometry == null) return null;

    return geoJsonFeature(
      id: poi.id,
      geometry: geometry,
      properties: _statusProperties,
    );
  }

  Map<String, dynamic> get _statusProperties => {
    'favourite': isFavourite,
    if (isInShade != null) 'inShade': isInShade,
  };
}
