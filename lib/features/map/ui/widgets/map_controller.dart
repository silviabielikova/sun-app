import 'package:flutter/foundation.dart';
import 'package:flutter_test_project/types/geo_bounds.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../types/lat_lon.dart';

class MapController {
  MapLibreMapController? _map;

  bool get isAttached => _map != null;

  void attach(MapLibreMapController map) => _map = map;

  void detach() => _map = null;

  final ValueNotifier<double> bearing = ValueNotifier(0);

  void dispose() {
    bearing.dispose();
  }

  LatLon? get cameraCenter {
    final target = _map?.cameraPosition?.target;
    return target == null ? null : LatLon(target.latitude, target.longitude);
  }

  Future<void> zoomIn() async {
    await _map?.animateCamera(CameraUpdate.zoomIn());
  }

  Future<void> zoomOut() async {
    await _map?.animateCamera(CameraUpdate.zoomOut());
  }

  Future<void> resetNorth() async {
    await _map?.animateCamera(CameraUpdate.bearingTo(0));
  }

  Future<bool> goToMyLocation({double zoom = 17.5}) async {
    final map = _map;
    if (map == null) return false;
    try {
      final position = await map.requestMyLocationLatLng();
      if (position == null) return false;
      await map.animateCamera(CameraUpdate.newLatLngZoom(position, zoom));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> animateTo(
    LatLon target, {
    double? zoom,
    double offsetMeters = 0,
  }) async {
    final adjustedTarget = offsetMeters == 0
        ? target
        : target.offset(
            meters: offsetMeters,
            bearingDegrees: bearing.value + 180,
          );

    final latLng = LatLng(adjustedTarget.latitude, adjustedTarget.longitude);
    await _map?.animateCamera(
      zoom == null
          ? CameraUpdate.newLatLng(latLng)
          : CameraUpdate.newLatLngZoom(latLng, zoom),
    );
  }

  Future<GeoBounds?> visibleViewport() async {
    final map = _map;
    if (map == null) return null;
    final b = await map.getVisibleRegion();
    return GeoBounds(
      south: b.southwest.latitude,
      west: b.southwest.longitude,
      north: b.northeast.latitude,
      east: b.northeast.longitude,
    );
  }
}
