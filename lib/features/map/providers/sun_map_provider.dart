import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../types/result.dart';
import '../../poi/data/poi_repository.dart';
import '../../poi/model/poi.dart';
import '../../shadow/data/shade_service.dart';

class SunMapProvider extends ChangeNotifier {
  SunMapProvider({
    required PoiRepository poiRepository,
    required ShadeService shadeService,
  }) : _poiRepository = poiRepository,
       _shadeService = shadeService;

  final PoiRepository _poiRepository;
  final ShadeService _shadeService;

  List<POI> _pois = const [];
  Map<String, bool?> _shades = const {};

  List<POI> get pois => _pois;

  Map<String, bool?> get shades => _shades;

  // TODO: make argument TimeOfDay, set date internally
  String shadeTileUrlTemplate(DateTime datetime) =>
      _shadeService.tileUrlTemplate(datetime);

  Future<void> fetchAndUpdatePOIs({
    required double south,
    required double west,
    required double north,
    required double east,
    required DateTime datetime,
  }) async {
    final result = await _poiRepository.getPoisInBounds(
      south: south,
      west: west,
      north: north,
      east: east,
    );

    final List<POI> pois;
    switch (result) {
      case Ok<List<POI>>():
        pois = result.value;
      case Error<List<POI>>():
        debugPrint('POI fetch failed: ${result.error}');
        return;
    }

    final shades = <String, bool?>{};
    for (final poi in pois) {
      final shadeResult = await _shadeService.isInShade(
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
      shades[poi.id] = shade;
    }

    _pois = List.unmodifiable(pois);
    _shades = Map.unmodifiable(shades);
    notifyListeners();
  }
}
