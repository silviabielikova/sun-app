import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../types/lat_lon.dart';

class MapViewport {
  const MapViewport({
    required this.south,
    required this.west,
    required this.north,
    required this.east,
  });

  final double south;
  final double west;
  final double north;
  final double east;
}

class MapController {
  MapLibreMapController? _map;

  bool get isAttached => _map != null;

  void attach(MapLibreMapController map) => _map = map;

  void detach() => _map = null;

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

  Future<void> animateTo(LatLon target, {double? zoom}) async {
    final latLng = LatLng(target.latitude, target.longitude);
    await _map?.animateCamera(
      zoom == null
          ? CameraUpdate.newLatLng(latLng)
          : CameraUpdate.newLatLngZoom(latLng, zoom),
    );
  }

  Future<MapViewport?> visibleViewport() async {
    final map = _map;
    if (map == null) return null;
    final b = await map.getVisibleRegion();
    return MapViewport(
      south: b.southwest.latitude,
      west: b.southwest.longitude,
      north: b.northeast.latitude,
      east: b.northeast.longitude,
    );
  }
}
