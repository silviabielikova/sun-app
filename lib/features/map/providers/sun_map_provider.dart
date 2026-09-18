import 'package:flutter/foundation.dart';

import '../../poi/data/poi_repository.dart';
import '../../poi/model/poi.dart';
import '../../shadow/data/shadow_data_source.dart';

class SunMapProvider extends ChangeNotifier {
  SunMapProvider({
    required PoiRepository poiDataSource,
    required ShadowDataSource shadowDataSource,
  })  : _poiDataSource = poiDataSource,
        _shadowDataSource = shadowDataSource;

  final PoiRepository _poiDataSource;
  final ShadowDataSource _shadowDataSource;

  final DateTime selectedTime = DateTime(2026, 8, 8, 14);

  List<POI> _pois = [];
  List<POI> get pois => _pois;

  String shadowTileUrlTemplate() => _shadowDataSource.tileUrlTemplate(selectedTime);

  Future<void> fetchAndUpdatePOIs({
    required double south,
    required double west,
    required double north,
    required double east,
  }) async {
    List<POI> rawPois;
    try {
      rawPois = await _poiDataSource.getPoisInBounds(
        south: south,
        west: west,
        north: north,
        east: east,
      );
    } catch (e) {
      debugPrint('POI fetch failed: $e');
      return;
    }

    final withShade = <POI>[];
    for (final poi in rawPois) {
      final shade = await _shadowDataSource.isInShade(
        lat: poi.position.latitude,
        lon: poi.position.longitude,
        dateTime: selectedTime,
      );
      withShade.add(poi.copyWithShade(shade));
    }

    _pois = withShade;
    notifyListeners();
  }
}