import 'package:flutter/services.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../core/config/constants.dart';
import '../poi/model/area/area_poi.dart';
import '../poi/model/poi.dart';
import '../poi/model/point/point_poi.dart';
import '../poi/presentation/poi_geojson_mapper.dart';
import '../poi/presentation/poi_type_visual.dart';

const _pointPOISourceId = 'poi-source';
const _areaPOISourceId = 'poi-polygon-source';
const _shadowSourceId = 'shadow-source';
const _shadowLayerId = 'shadow-layer';
const _polygonLayerId = 'poi-polygon-layer';
const _poiCircleLayerId = 'poi-circle-layer';
const _poiIconLayerId = 'poi-icon-layer';
const _poiLabelLayerId = 'poi-label-layer';

class SunMapLayers {
  SunMapLayers(this._controller);

  final MapLibreMapController _controller;

  Future<void> addAll(String shadeTileUrl) async {
    await _addSources();
    await _registerPoiIcons();
    await _addPolygonLayer();
    await _addShadowLayer(shadeTileUrl);
    await _addMarkerLayers();
  }

  Future<void> updateShadow(String shadeTileUrl) async {
    await _controller.removeLayer(_shadowLayerId);
    await _controller.removeSource(_shadowSourceId);

    await _addShadowSource(shadeTileUrl);
    await _controller.addRasterLayer(
      _shadowSourceId,
      _shadowLayerId,
      const RasterLayerProperties(),
      minzoom: 17,
      belowLayerId: _poiCircleLayerId,
    );
  }

  Future<void> setPois(List<POI> pois, Map<String, bool?> shades) async {
    final pointFeatures = pois
        .whereType<PointPOI>()
        .map((poi) => poiToPointGeoJsonFeature(poi, shades[poi.id]))
        .toList();

    final polygonFeatures = pois
        .whereType<AreaPOI>()
        .map((poi) => poiToPolygonGeoJsonFeature(poi, shades[poi.id]))
        .toList();

    await _controller.setGeoJsonSource(_pointPOISourceId, {
      'type': 'FeatureCollection',
      'features': pointFeatures,
    });

    await _controller.setGeoJsonSource(_areaPOISourceId, {
      'type': 'FeatureCollection',
      'features': polygonFeatures,
    });
  }

  Future<void> _registerPoiIcons() async {
    for (final visual in POITypeIcons.values) {
      final bytes = await rootBundle.load(visual.iconAssetPath);
      await _controller.addImage(visual.iconName, bytes.buffer.asUint8List());
    }
  }

  Future<void> _addSources() async {
    await _controller.addSource(_pointPOISourceId, _emptyGeoJsonSource());
    await _controller.addSource(_areaPOISourceId, _emptyGeoJsonSource());
  }

  GeojsonSourceProperties _emptyGeoJsonSource() {
    return GeojsonSourceProperties(
      data: <String, dynamic>{
        'type': 'FeatureCollection',
        'features': <dynamic>[],
      },
    );
  }

  Future<void> _addPolygonLayer() async {
    await _controller.addFillLayer(
      _areaPOISourceId,
      _polygonLayerId,
      FillLayerProperties(
        fillColor: [Expressions.get, 'color'],
        fillOpacity: 0.2,
        fillOutlineColor: [Expressions.get, 'color'],
      ),
      minzoom: 14,
    );
  }

  Future<void> _addShadowSource(String shadeTileUrl) async {
    await _controller.addSource(
      _shadowSourceId,
      RasterSourceProperties(
        tiles: [shadeTileUrl],
        tileSize: shadowTileSize.toDouble(),
      ),
    );
  }

  Future<void> _addShadowLayer(String shadeTileUrl) async {
    await _addShadowSource(shadeTileUrl);
    await _controller.addRasterLayer(
      _shadowSourceId,
      _shadowLayerId,
      const RasterLayerProperties(),
      minzoom: 17,
    );
  }

  Future<void> _addMarkerLayers() async {
    // background circle
    await _controller.addLayer(
      _pointPOISourceId,
      _poiCircleLayerId,
      CircleLayerProperties(
        circleRadius: 14,
        circleColor: [Expressions.get, 'color'],
        circleStrokeColor: '#ffffff',
        circleStrokeWidth: 2,
      ),
      minzoom: 18,
    );

    // category icon on top of the circle
    await _controller.addLayer(
      _pointPOISourceId,
      _poiIconLayerId,
      SymbolLayerProperties(
        iconImage: [Expressions.get, 'icon'],
        iconSize: 1,
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
      ),
      minzoom: 18,
    );

    // label below marker
    await _controller.addLayer(
      _pointPOISourceId,
      _poiLabelLayerId,
      SymbolLayerProperties(
        textField: [Expressions.get, 'name'],
        textSize: 12,
        textOffset: [0, 1.6],
        textAnchor: 'top',
        textOptional: true,
        textFont: ['Noto Sans Regular'],
        textColor: '#333333',
        textHaloColor: '#ffffff',
        textHaloWidth: 1.5,
      ),
      minzoom: 18,
    );
  }
}
