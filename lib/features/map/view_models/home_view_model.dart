import 'package:flutter/material.dart';
import 'package:flutter_test_project/core/config/constants.dart';
import 'package:flutter_test_project/features/weather/data/weather_repository.dart';
import 'package:flutter_test_project/features/weather/model/weather_forecast.dart';
import 'package:flutter_test_project/types/lat_lon.dart';

import '../../../types/result.dart';
import '../../poi/data/poi_repository.dart';
import '../../poi/model/poi.dart';
import '../../shadow/data/shade_service.dart';
import '../types/filter_control_types.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required PoiRepository poiRepository,
    required ShadeService shadeService,
    required WeatherRepository weatherRepository,
  }) : _poiRepository = poiRepository,
       _shadeService = shadeService,
       _weatherRepository = weatherRepository;

  final PoiRepository _poiRepository;
  final ShadeService _shadeService;
  final WeatherRepository _weatherRepository;

  List<POI> _pois = const [];

  List<POI> get pois => _pois;

  Map<String, bool?> _shades = const {};

  Map<String, bool?> get shades => _shades;

  FilterControlType? _activeControl;

  FilterControlType? get activeControl => _activeControl;

  TimeOfDay _selectedTime = const TimeOfDay(hour: 11, minute: 0);

  TimeOfDay get selectedTime => _selectedTime;

  DateTime get selectedDateTime =>
      DateTime(2026, 10, 17, _selectedTime.hour, _selectedTime.minute);

  String? _selectedPoiId;

  POI? get selectedPoi =>
      _pois.where((p) => p.id == _selectedPoiId).firstOrNull;

  WeatherForecast? _weather;

  WeatherForecast? get weather => _weather;

  String get shadeTileUrl => _shadeService.tileUrlTemplate(selectedDateTime);

  void selectControl(FilterControlType type) {
    _activeControl = type;
    notifyListeners();
  }

  void setTime(TimeOfDay time) {
    _selectedTime = time;
    _activeControl = FilterControlType.timePicker;
    notifyListeners();
  }

  void selectPoi(String id) {
    _selectedPoiId = id;
    notifyListeners();
  }

  void clearSelection() {
    _selectedPoiId = null;
    notifyListeners();
  }

  Future<void> getTodayForecast() async {
    final result = await _weatherRepository.getTodayForecast(
      location: LatLon(targetLat, targetLon),
    );

    switch (result) {
      case Ok<WeatherForecast>():
        _weather = result.value;
        notifyListeners();
      case Error<WeatherForecast>():
        debugPrint('Weather forecast fetch failed: ${result.error}');
        return;
    }
  }

  Future<void> fetchAndUpdatePOIs({
    required double south,
    required double west,
    required double north,
    required double east,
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
        dateTime: selectedDateTime,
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
