import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../types/result.dart';
import '../../poi/data/poi_repository.dart';
import '../../poi/model/poi.dart';
import '../../shadow/data/shade_service.dart';

class SunMapProvider extends ChangeNotifier {
  SunMapProvider({
    required PoiRepository poiRepository,
    required ShadeService shadowDataSource,
  }) : _poiRepository = poiRepository,
       _shadowDataSource = shadowDataSource;

  final PoiRepository _poiRepository;
  final ShadeService _shadowDataSource;

  List<POI> _pois = [];

  List<POI> get pois => _pois;

  // TODO: make argument TimeOfDay, set date internally
  String shadowTileUrlTemplate(DateTime datetime) =>
      _shadowDataSource.tileUrlTemplate(datetime);

  Future<void> fetchAndUpdatePOIs({
    required double south,
    required double west,
    required double north,
    required double east,
    required DateTime datetime
  }) async {
    final result = await _poiRepository.getPoisInBounds(
      south: south,
      west: west,
      north: north,
      east: east,
    );

    final List<POI> rawPois;
    switch (result) {
      case Ok<List<POI>>():
        rawPois = result.value;
      case Error<List<POI>>():
        debugPrint('POI fetch failed: ${result.error}');
        return;
    }

    final withShade = <POI>[];
    for (final poi in rawPois) {
      final shadeResult = await _shadowDataSource.isInShade(
        position: poi.position,
        dateTime: datetime,
      );

      final bool? shade;
      switch (shadeResult) {
        case Ok<bool>():
          shade = shadeResult.value;
        case Error<bool>():
          debugPrint('isInShade failed for ${poi.id}: ${shadeResult.error}');
          shade = null;
      }
      withShade.add(poi.copyWithShade(shade));
    }

    _pois = withShade;
    notifyListeners();
  }
}
