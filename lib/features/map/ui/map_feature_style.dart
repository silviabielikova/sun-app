import '../../../core/theme/feature_colors.dart';

class MapFeatureStyle {
  const MapFeatureStyle({this.colors = FeatureColors.standard});

  final FeatureColors colors;

  // zoom levels at which layers appear
  static const polygonMinZoom = 16.0;
  static const treeMinZoom = 15.0;
  static const shadowMinZoom = 16.5;
  static const markerCircleMinZoom = 17.2;
  static const markerSymbolMinZoom = 17.2;
  static const markerLabelMinZoom = 17.2;
  static const favouriteMinZoom = 13.0;

  // labels
  static const labelFont = ['Noto Sans Regular'];
  static const labelSize = 12.0;
  static const labelOffset = <double>[0, 1.6];
  static const labelHaloWidth = 1.5;
  static const labelAnchor = 'top';
  static const labelOptional = true;

  // markers
  static const markerRadius = 15.0;
  static const markerOutlineWidth = 2.5;
  static const markerIconSize = 2.3;
  static const markerIconAllowOverlap = true;
  static const markerIconIgnorePlacement = false;

  static const favouriteIconSize = 0.15;
  static const favouriteIconOffset = [85.0, -85.0];
  static const favouriteIconAllowOverlap = true;
  static const favouriteIconIgnorePlacement = true;

  // polygons
  static const polygonOpacity = 0.0;
  static const areaOutlineWidth = 2;

  // trees
  static const treeOutlineWidth = 0.0;
  static const treeRadiusZoomStart = 15.0;
  static const treeRadiusZoomEnd = 20.0;

  // tree radius in pixels at the two end zooms (interpolated in between)
  static const treeRadiusAtZoomStart = 1.9;
  static const treeRadiusAtZoomEnd = 61.5;

  //TODO: move
  // data
  static const treesAsset = 'assets/trees.geojson';
  static const favouriteHeartAsset = 'assets/icons/heart.png';
}
