import 'dart:math';

import 'package:flutter/material.dart';
import 'package:sun_app/types/geo_bounds.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../core/config/constants.dart';
import '../../../../core/config/env.dart';
import '../../../../core/theme/feature_colors.dart';
import '../../../../types/lat_lon.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../map_feature_style.dart';
import '../sun_map_layers.dart';
import 'map_controller.dart';

class SunMap extends StatefulWidget {
  const SunMap({
    super.key,
    required this.pois,
    required this.shadeTileUrl,
    this.onPoiTapped,
    this.onViewportChanged,
    this.controller,
    this.myLocationEnabled = false,
    this.initialCenter,
    this.initialZoom = 15,
    this.onMapTap,
  });

  final List<PoiWithStatus> pois;
  final String shadeTileUrl;

  final ValueChanged<String>? onPoiTapped;
  final VoidCallback? onMapTap;

  final Function(GeoBounds bounds, double zoom)? onViewportChanged;

  final MapController? controller;
  final bool myLocationEnabled;

  final LatLon? initialCenter;
  final double initialZoom;

  @override
  State<SunMap> createState() => _SunMapState();
}

class _SunMapState extends State<SunMap> {
  MapLibreMapController? _controller;
  SunMapLayers? _layers;

  bool _styleLoaded = false;

  @override
  void didUpdateWidget(SunMap oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach();
      final controller = _controller;
      if (controller != null) widget.controller?.attach(controller);
    }

    if (!_styleLoaded) return;

    if (!identical(oldWidget.pois, widget.pois)) {
      _layers?.setPois(widget.pois);
    }
    if (oldWidget.shadeTileUrl != widget.shadeTileUrl) {
      _layers?.setShadow(widget.shadeTileUrl);
    }
  }

  @override
  void dispose() {
    _controller?.onFeatureTapped.remove(_onFeatureTapped);
    widget.controller?.detach();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final center =
        widget.initialCenter ??
        LatLon(Env.targetLat, Env.targetLon);

    return MapLibreMap(
      initialCameraPosition: CameraPosition(
        target: LatLng(center.latitude, center.longitude),
        zoom: widget.initialZoom,
      ),
      minMaxZoomPreference: const MinMaxZoomPreference(13.5, 19),
      styleString: Env.basemapStyleUrl,
      onMapCreated: _onMapCreated,
      onStyleLoadedCallback: _onStyleLoaded,
      trackCameraPosition: true,
      onCameraIdle: _onCameraIdle,
      onCameraMove: (position) {
        widget.controller?.bearing.value = position.bearing;
      },
      panInertia: PanInertia.short,
      myLocationEnabled: widget.myLocationEnabled,
      myLocationTrackingMode: MyLocationTrackingMode.tracking,
      onMapClick: (point, latLng) => widget.onMapTap?.call(),
    );
  }

  void _onMapCreated(MapLibreMapController controller) {
    _controller = controller;
    widget.controller?.attach(controller);

    final colors =
        Theme.of(context).extension<FeatureColors>() ?? FeatureColors.standard;
    _layers = SunMapLayers(controller, style: MapFeatureStyle(colors: colors));

    controller.onFeatureTapped.add(_onFeatureTapped);
  }

  Future<void> _onStyleLoaded() async {
    _styleLoaded = false;

    final url = widget.shadeTileUrl;
    await _layers?.addAll(url);
    if (!mounted) return;
    _styleLoaded = true;

    if (widget.shadeTileUrl != url) _layers?.setShadow(widget.shadeTileUrl);
    _layers?.setPois(widget.pois);

    await _emitViewport();
  }

  void _onCameraIdle() {
    if (!_styleLoaded) return;
    _emitViewport();
  }

  void _onFeatureTapped(
    Point<double> point,
    LatLng coordinates,
    String id,
    String layerId,
    Annotation? annotation,
  ) {
    widget.onPoiTapped?.call(id);
  }

  Future<void> _emitViewport() async {
    if (_controller == null || widget.onViewportChanged == null) return;

    final bounds = await _controller!.getVisibleRegion();
    if (!mounted) return;

    final zoom = _controller!.cameraPosition?.zoom;
    if (zoom == null) return;

    widget.onViewportChanged?.call(
      GeoBounds(
        south: bounds.southwest.latitude,
        west: bounds.southwest.longitude,
        north: bounds.northeast.latitude,
        east: bounds.northeast.longitude,
      ),
      zoom,
    );
  }
}
