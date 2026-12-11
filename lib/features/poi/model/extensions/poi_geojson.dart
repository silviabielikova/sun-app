import 'package:flutter_test_project/features/poi/model/point/food_venue.dart';

import '../poi.dart';

Map<String, dynamic> geoJsonFeature({
  required String id,
  required Map<String, dynamic> geometry,
  Map<String, dynamic> properties = const {},
}) => {
  'type': 'Feature',
  'id': id,
  'geometry': geometry,
  'properties': properties,
};

extension PoiGeoJson on POI {
  Map<String, dynamic> get pointGeometry => {
    'type': 'Point',
    'coordinates': [anchorPosition.longitude, anchorPosition.latitude],
  };

  Map<String, dynamic> get geoJsonProperties => {
    'name': name,
    'type': type.name,
  };

  Map<String, dynamic> toPointFeature() => geoJsonFeature(
    id: id,
    geometry: pointGeometry,
    properties: geoJsonProperties,
  );
}
