import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/config/constants.dart';
import '../../../core/theme/feature_colors.dart';
import '../../../shared/widgets/map/map_sprite_renderer.dart';
import '../../poi/model/poi_type.dart';
import '../../poi/ui/extensions/poi_type_ui.dart';
import '../../poi_with_status/model/extensions/poi_with_status_geojson.dart';
import '../../poi_with_status/model/poi_with_status.dart';
import '../../shadow/model/sun_exposure.dart';
import '../../shadow/ui/extensions/sun_exposure_ui.dart';
import 'map_feature_style.dart';

const _pointPOISourceId = 'poi-source';
const _areaPOISourceId = 'poi-polygon-source';

const _polygonLayerId = 'poi-polygon-layer';
const _polygonLineLayerId = 'poi-polygon-line-layer';
const _poiCircleLayerId = 'poi-circle-layer';
const _poiPartlyBgLayerId = 'poi-partly-bg-layer';
const _poiIconLayerId = 'poi-icon-layer';
const _poiLabelLayerId = 'poi-label-layer';

const _favIconLayerId = 'fav-poi-icon-layer';
const _favCircleLayerId = 'fav-poi-circle-layer';
const _favPartlyBgLayerId = 'fav-poi-partly-bg-layer';
const _favHeartLayerId = 'fav-poi-heart-layer';
const _favLabelLayerId = 'fav-poi-label-layer';
const _favouriteIconName = 'poi-favourite-heart';
const _partlyShadedBgName = 'poi-bg-partly-shaded';

const _shadowSourceId = 'shadow-source';
const _shadowLayerId = 'shadow-layer';

const _treesSourceId = 'trees-source';
const _treesLayerId = 'trees-layer';

class SunMapLayers {
  SunMapLayers(this._controller, {this.style = const MapFeatureStyle()});

  final MapLibreMapController _controller;
  final MapFeatureStyle style;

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
      belowLayerId: _treesLayerId,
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
    // type icons
    for (final type in POIType.values) {
      final bytes = await MapSpriteRenderer.iconToPng(
        type.icon,
        size: MapFeatureStyle.markerIconSize,
        color: style.colors.onSunShade,
      );
      await _controller.addImage(type.spriteName, bytes);
    }

    // half and half circle
    final partlyBytes = await MapSpriteRenderer.gradientCircleToPng(
      radius: MapFeatureStyle.markerRadius,
      strokeWidth: MapFeatureStyle.markerOutlineWidth,
      gradient: style.colors.partlyShadedGradient,
      outlineColor: style.colors.markerOutline,
    );
    await _controller.addImage(_partlyShadedBgName, partlyBytes);

    // favourite icon
    final bytes = await MapSpriteRenderer.iconToPng(
      Symbols.favorite,
      size: MapFeatureStyle.favouriteIconSize,
      color: style.colors.favourite,
      fill: true
    );
    await _controller.addImage(_favouriteIconName, bytes);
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
        fillColor: _sunExposureColorExpression,
        fillOpacity: MapFeatureStyle.polygonOpacity,
        fillOutlineColor: style.colors.areaOutline.toMapHex(),
      ),
      minzoom: MapFeatureStyle.polygonMinZoom,
    );

    await _controller.addLineLayer(
      _areaPOISourceId,
      _polygonLineLayerId,
      LineLayerProperties(
        lineColor: style.colors.areaOutline.toMapHex(),
        lineWidth: MapFeatureStyle.areaOutlineWidth,
        lineJoin: 'round',
      ),
      minzoom: MapFeatureStyle.polygonMinZoom,
    );
  }

  List<Object> get _sunExposureColorExpression => [
    Expressions.match,
    [Expressions.get, 'sunExposure'],
    for (final exposure in SunExposure.values) ...[
      exposure.name,
      exposure.color(style.colors).toMapHex(),
    ],
    style.colors.unknown.toMapHex(),
  ];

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
          Expressions.interpolate,
          ['exponential', 2],
          [Expressions.zoom],
          MapFeatureStyle.treeRadiusZoomStart,
          MapFeatureStyle.treeRadiusAtZoomStart,
          MapFeatureStyle.treeRadiusZoomEnd,
          MapFeatureStyle.treeRadiusAtZoomEnd,
        ],
        circleColor: style.colors.tree.toMapHex(),
        circleStrokeWidth: MapFeatureStyle.treeOutlineWidth,
      ),
      minzoom: MapFeatureStyle.treeMinZoom,
    );
  }

  Future<void> _addMarkerLayers() async {
    // 1. regular POIs
    await _addPoiMarkerGroup(
      circleLayerId: _poiCircleLayerId,
      partlyBgLayerId: _poiPartlyBgLayerId,
      iconLayerId: _poiIconLayerId,
      labelLayerId: _poiLabelLayerId,
      filter: const [
        Expressions.notEqual,
        [Expressions.get, 'favourite'],
        true,
      ],
      circleMinZoom: MapFeatureStyle.markerCircleMinZoom,
      symbolMinZoom: MapFeatureStyle.markerSymbolMinZoom,
      labelMinZoom: MapFeatureStyle.markerLabelMinZoom,
      includeHeartBadge: false,
    );

    // 2. favourite POIs
    await _addPoiMarkerGroup(
      circleLayerId: _favCircleLayerId,
      partlyBgLayerId: _favPartlyBgLayerId,
      iconLayerId: _favIconLayerId,
      labelLayerId: _favLabelLayerId,
      filter: const [
        Expressions.equal,
        [Expressions.get, 'favourite'],
        true,
      ],
      circleMinZoom: MapFeatureStyle.favouriteMinZoom,
      symbolMinZoom: MapFeatureStyle.favouriteMinZoom,
      labelMinZoom: MapFeatureStyle.favouriteMinZoom,
      includeHeartBadge: true,
    );
  }

  Future<void> _addPoiMarkerGroup({
    required String circleLayerId,
    required String partlyBgLayerId,
    required String iconLayerId,
    required String labelLayerId,
    required List<Object> filter,
    required double circleMinZoom,
    required double symbolMinZoom,
    required double labelMinZoom,
    required bool includeHeartBadge,
  }) async {
    // background circle
    await _controller.addLayer(
      _pointPOISourceId,
      circleLayerId,
      CircleLayerProperties(
        circleRadius: MapFeatureStyle.markerRadius,
        circleColor: _sunExposureColorExpression,
        circleStrokeColor: style.colors.markerOutline.toMapHex(),
        circleStrokeWidth: MapFeatureStyle.markerOutlineWidth,
      ),
      filter: [
        Expressions.all,
        filter,
        [
          Expressions.notEqual,
          [Expressions.get, 'sunExposure'],
          SunExposure.partlyShaded.name,
        ],
      ],
      minzoom: circleMinZoom,
    );

    // diagonal split circle sprite (partlyShaded only)
    await _controller.addLayer(
      _pointPOISourceId,
      partlyBgLayerId,
      const SymbolLayerProperties(
        iconImage: _partlyShadedBgName,
        iconSize: 1.0,
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
      ),
      filter: [
        Expressions.all,
        filter,
        [
          Expressions.equal,
          [Expressions.get, 'sunExposure'],
          SunExposure.partlyShaded.name,
        ],
      ],
      minzoom: circleMinZoom,
    );

    // category icon
    await _controller.addLayer(
      _pointPOISourceId,
      iconLayerId,
      SymbolLayerProperties(
        iconImage: [
          Expressions.match,
          [Expressions.get, 'type'],
          for (final type in POIType.values) ...[type.name, type.spriteName],
          '',
        ],
        iconAllowOverlap: MapFeatureStyle.markerIconAllowOverlap,
        iconIgnorePlacement: MapFeatureStyle.markerIconIgnorePlacement,
      ),
      filter: filter,
      minzoom: symbolMinZoom,
    );

    // heart badge (favourites only)
    if (includeHeartBadge) {
      await _controller.addLayer(
        _pointPOISourceId,
        _favHeartLayerId,
        SymbolLayerProperties(
          iconImage: _favouriteIconName,
          iconOffset: MapFeatureStyle.favouriteIconOffset,
          iconAllowOverlap: MapFeatureStyle.favouriteIconAllowOverlap,
          iconIgnorePlacement: MapFeatureStyle.favouriteIconIgnorePlacement,
        ),
        filter: filter,
        minzoom: symbolMinZoom,
      );
    }

    // label below marker
    await _controller.addLayer(
      _pointPOISourceId,
      labelLayerId,
      SymbolLayerProperties(
        textField: [Expressions.get, 'name'],
        textSize: MapFeatureStyle.labelSize,
        textOffset: MapFeatureStyle.labelOffset,
        textAnchor: MapFeatureStyle.labelAnchor,
        textOptional: MapFeatureStyle.labelOptional,
        textFont: MapFeatureStyle.labelFont,
        textColor: style.colors.labelText.toMapHex(),
        textHaloColor: style.colors.labelHalo.toMapHex(),
        textHaloWidth: MapFeatureStyle.labelHaloWidth,
        textIgnorePlacement: MapFeatureStyle.labelIgnorePlacement
      ),
      filter: filter,
      minzoom: labelMinZoom,
    );
  }
}
