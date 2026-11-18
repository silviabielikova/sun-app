import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../core/config/constants.dart';
import '../../../core/theme/feature_colors.dart';
import '../../poi/model/poi_type.dart';
import '../../poi/ui/extensions/poi_type_ui.dart';
import '../../poi_with_status/model/extensions/poi_with_status_geojson.dart';
import '../../poi_with_status/model/poi_with_status.dart';
import 'map_feature_style.dart';

const _pointPOISourceId = 'poi-source';
const _areaPOISourceId = 'poi-polygon-source';

const _polygonLayerId = 'poi-polygon-layer';
const _polygonLineLayerId = 'poi-polygon-line-layer';
const _poiCircleLayerId = 'poi-circle-layer';
const _poiIconLayerId = 'poi-icon-layer';
const _poiLabelLayerId = 'poi-label-layer';

const _shadowSourceId = 'shadow-source';
const _shadowLayerId = 'shadow-layer';

const _treesSourceId = 'trees-source';
const _treesLayerId = 'trees-layer';

const _colors = FeatureColors.standard;

class SunMapLayers {
  SunMapLayers(this._controller);

  final MapLibreMapController _controller;

  Future<void> addAll(String shadeTileUrl) async {
    await _addSources(shadeTileUrl);
    await _registerIcons();
    await _addLayers();
  }

  Future<void> setShadow(String shadeTileUrl) async {
    await _controller.removeLayer(_shadowLayerId);
    await _controller.removeSource(_shadowSourceId);

    await _addShadowSource(shadeTileUrl);
    await _controller.addRasterLayer(
      _shadowSourceId,
      _shadowLayerId,
      const RasterLayerProperties(),
      minzoom: MapFeatureStyle.shadowMinZoom,
      belowLayerId: _poiCircleLayerId,
    );
  }

  Future<void> setPois(List<PoiWithStatus> pois) async {
    await _controller.setGeoJsonSource(_pointPOISourceId, {
      'type': 'FeatureCollection',
      'features': pois.map((p) => p.toPointFeature()).toList(),
    });

    await _controller.setGeoJsonSource(_areaPOISourceId, {
      'type': 'FeatureCollection',
      'features': pois.map((p) => p.toPolygonFeature()).nonNulls.toList(),
    });
  }

  Future<void> _addSources(String shadeTileUrl) async {
    await _controller.addGeoJsonSource(
      _pointPOISourceId,
      _emptyGeoJsonSource(),
    );
    await _controller.addGeoJsonSource(_areaPOISourceId, _emptyGeoJsonSource());

    final raw = await rootBundle.loadString(MapFeatureStyle.treesAsset);
    await _controller.addGeoJsonSource(_treesSourceId, jsonDecode(raw));

    await _addShadowSource(shadeTileUrl);
  }

  Future<void> _addShadowSource(String shadeTileUrl) async {
    await _controller.addSource(
      _shadowSourceId,
      RasterSourceProperties(
        tiles: [shadeTileUrl],
        tileSize: AppConstants.shadowTileSize.toDouble(),
        minzoom: MapFeatureStyle.shadowMinZoom,
      ),
    );
  }

  Map<String, dynamic> _emptyGeoJsonSource() {
    return {'type': 'FeatureCollection', 'features': <dynamic>[]};
  }

  Future<void> _registerIcons() async {
    for (final type in POIType.values) {
      final icon = type.icon;
      final bytes = await rootBundle.load(icon.iconAssetPath);
      await _controller.addImage(icon.iconName, bytes.buffer.asUint8List());
    }
  }

  Future<void> _addLayers() async {
    await _addPolygonLayers();
    await _addShadowLayer();
    await _addTreeLayer();
    await _addMarkerLayers();
  }

  Future<void> _addPolygonLayers() async {
    await _controller.addFillLayer(
      _areaPOISourceId,
      _polygonLayerId,
      FillLayerProperties(
        fillOpacity: 0,
        fillOutlineColor: _colors.areaOutline.toMapHex(),
      ),
      minzoom: MapFeatureStyle.polygonMinZoom,
    );

    await _controller.addLineLayer(
      _areaPOISourceId,
      _polygonLineLayerId,
      LineLayerProperties(
        lineColor: _colors.areaOutline.toMapHex(),
        lineWidth: MapFeatureStyle.areaOutlineWidth,
        lineJoin: 'round',
      ),
      minzoom: MapFeatureStyle.polygonMinZoom,
    );
  }

  Future<void> _addShadowLayer() async {
    await _controller.addRasterLayer(
      _shadowSourceId,
      _shadowLayerId,
      const RasterLayerProperties(),
      minzoom: MapFeatureStyle.shadowMinZoom,
    );
  }

  Future<void> _addTreeLayer() async {
    await _controller.addLayer(
      _treesSourceId,
      _treesLayerId,
      CircleLayerProperties(
        circleRadius: [
          'interpolate',
          ['exponential', 2],
          ['zoom'],
          MapFeatureStyle.treeRadiusZoomStart,
          MapFeatureStyle.treeRadiusAtZoomStart,
          MapFeatureStyle.treeRadiusZoomEnd,
          MapFeatureStyle.treeRadiusAtZoomEnd,
        ],
        circleColor: _colors.tree.toMapHex(),
        circleStrokeWidth: MapFeatureStyle.treeOutlineWidth,
      ),
      minzoom: MapFeatureStyle.treeMinZoom,
    );
  }

  Future<void> _addMarkerLayers() async {
    // background circle
    await _controller.addLayer(
      _pointPOISourceId,
      _poiCircleLayerId,
      CircleLayerProperties(
        circleRadius: MapFeatureStyle.markerRadius,
        circleColor: [
          'case',
          [
            '==',
            ['get', 'inShade'],
            true,
          ],
          _colors.shade.toMapHex(),
          [
            '==',
            ['get', 'inShade'],
            false,
          ],
          _colors.sun.toMapHex(),
          _colors.unknown.toMapHex(),
        ],
        circleStrokeColor: [
          'case',
          [
            '==',
            ['get', 'favourite'],
            true,
          ],
          _colors.favourite.toMapHex(),
          _colors.markerOutline.toMapHex(),
        ],
        circleStrokeWidth: MapFeatureStyle.markerOutlineWidth,
      ),
      minzoom: MapFeatureStyle.markerCircleMinZoom,
    );

    // category icon on top of the circle
    await _controller.addLayer(
      _pointPOISourceId,
      _poiIconLayerId,
      SymbolLayerProperties(
        iconImage: [
          'match',
          ['get', 'type'],
          for (final type in POIType.values) ...[type.name, type.icon.iconName],
          '',
        ],
        iconSize: MapFeatureStyle.markerIconSize,
        iconAllowOverlap: MapFeatureStyle.markerIconAllowOverlap,
        iconIgnorePlacement: MapFeatureStyle.markerIconIgnorePlacement,
      ),
      minzoom: MapFeatureStyle.markerSymbolMinZoom,
    );

    // label below marker
    await _controller.addLayer(
      _pointPOISourceId,
      _poiLabelLayerId,
      SymbolLayerProperties(
        textField: [Expressions.get, 'name'],
        textSize: MapFeatureStyle.labelSize,
        textOffset: MapFeatureStyle.labelOffset,
        textAnchor: MapFeatureStyle.labelAnchor,
        textOptional: MapFeatureStyle.labelOptional,
        textFont: MapFeatureStyle.labelFont,
        textColor: _colors.labelText.toMapHex(),
        textHaloColor: _colors.labelHalo.toMapHex(),
        textHaloWidth: MapFeatureStyle.labelHaloWidth,
      ),
      minzoom: MapFeatureStyle.markerLabelMinZoom,
    );
  }
}
