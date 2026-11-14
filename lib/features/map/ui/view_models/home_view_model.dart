import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test_project/core/config/constants.dart';
import 'package:flutter_test_project/features/auth/data/auth_repository.dart';
import 'package:flutter_test_project/features/favourite/data/favourites_repository.dart';
import 'package:flutter_test_project/features/poi/model/point/food_venue.dart';
import 'package:flutter_test_project/features/weather/data/weather_repository.dart';
import 'package:flutter_test_project/features/weather/model/weather_forecast.dart';
import 'package:flutter_test_project/types/lat_lon.dart';

import '../../../../types/result.dart';
import '../../../auth/model/app_user.dart';
import '../../../poi/data/poi_repository.dart';
import '../../../poi/model/poi.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../../../poi_with_status/model/poi_with_status_filter.dart';
import '../../../poi_with_status/model/sun_exposure_filter.dart';
import '../../../shadow/data/shade_service.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required PoiRepository poiRepository,
    required ShadeService shadeService,
    required WeatherRepository weatherRepository,
    required AuthRepository authRepository,
    required FavouritesRepository favouritesRepository,
  }) : _authRepository = authRepository,
       _favouritesRepository = favouritesRepository,
       _poiRepository = poiRepository,
       _shadeService = shadeService,
       _weatherRepository = weatherRepository {
    _userSubscription = _authRepository.userChanges.listen(_onUserChanged);
    _onUserChanged(_authRepository.currentUser);
  }

  final PoiRepository _poiRepository;
  final ShadeService _shadeService;
  final WeatherRepository _weatherRepository;
  final AuthRepository _authRepository;
  final FavouritesRepository _favouritesRepository;

  List<POI> _pois = const [];

  Map<String, bool?> _shades = const {};

  Set<String> _favouriteIds = const {};

  bool isFavourite(String poiId) => _favouriteIds.contains(poiId);

  List<PoiWithStatus> _poisWithStatus = const [];

  List<PoiWithStatus> get poisWithStatus => _poisWithStatus;

  POI? _selectedPoi;

  PoiWithStatus? get selectedPoiWithStatus {
    final poi = _selectedPoi;
    return poi == null ? null : _withStatus(poi);
  }

  TimeOfDay _selectedTime = const TimeOfDay(hour: 11, minute: 0);

  TimeOfDay get selectedTime => _selectedTime;

  DateTime get selectedDateTime =>
      DateTime(2026, 11, 8, _selectedTime.hour, _selectedTime.minute);

  WeatherForecast? _weather;

  WeatherForecast? get weather => _weather;

  String get shadeTileUrl => _shadeService.tileUrlTemplate(selectedDateTime);

  StreamSubscription<AppUser?>? _userSubscription;

  String? _userId;

  PoiWithStatusFilter _filter = const PoiWithStatusFilter(
    poiTypes: [],
    favouritesOnly: false,
    outdoorSeatingOnly: false,
    sunExposureFilter: SunExposureFilter.wherever,
  );

  PoiWithStatusFilter get filter => _filter;

  void updateFilter(PoiWithStatusFilter newFilter) {
    debugPrint(newFilter.toString());
    _filter = newFilter;
    _rebuildPois();
    notifyListeners();
  }

  PoiWithStatus _withStatus(POI poi) => PoiWithStatus(
    poi: poi,
    isFavourite: _favouriteIds.contains(poi.id),
    isInShade: _shades[poi.id],
  );

  void _rebuildPois() {
    final filtered = _pois.map(_withStatus).where((poiWithStatus) {
      if (_filter.poiTypes.isNotEmpty &&
          !_filter.poiTypes.contains(poiWithStatus.poi.type)) {
        return false;
      }

      if (_filter.favouritesOnly && !poiWithStatus.isFavourite) {
        return false;
      }

      //TODO: implement
      if (_filter.outdoorSeatingOnly && poiWithStatus is! FoodVenuePOI) {
        return false;
      }

      switch (_filter.sunExposureFilter) {
        case SunExposureFilter.wherever:
          break;
        case SunExposureFilter.inTheSun:
          if (poiWithStatus.isInShade != false) return false;
        case SunExposureFilter.inTheShade:
          if (poiWithStatus.isInShade != true) return false;
      }

      return true;
    }).toList();

    _poisWithStatus = List.unmodifiable(filtered);
  }

  void setTime(TimeOfDay time) {
    _selectedTime = time;
    notifyListeners();
  }

  void selectPoi(String id) {
    _selectedPoi = _pois.where((p) => p.id == id).firstOrNull;
    notifyListeners();
  }

  void clearSelection() {
    _selectedPoi = null;
    notifyListeners();
  }

  bool get isLoggedIn => _authRepository.currentUser != null;

  Future<void> _onUserChanged(AppUser? user) async {
    if (user?.id == _userId) return;

    _userId = user?.id;
    _favouriteIds = const {};
    _rebuildPois();
    notifyListeners();

    if (user == null) return;

    final result = await _favouritesRepository.getAll();

    if (_userId != user.id) return;

    switch (result) {
      case Ok<Set<String>>():
        _favouriteIds = result.value;
        _rebuildPois();
        notifyListeners();
      case Error<Set<String>>():
        debugPrint('Loading favourites failed: ${result.error}');
    }
  }

  Future<void> toggleFavourite(String poiId) async {
    if (!isLoggedIn) return;

    final wasFavourite = _favouriteIds.contains(poiId);
    _setFavouriteLocally(poiId, !wasFavourite);

    final result = wasFavourite
        ? await _favouritesRepository.remove(poiId)
        : await _favouritesRepository.add(poiId);

    if (result is Error<void>) {
      debugPrint('Toggling favourite failed: ${result.error}');
      _setFavouriteLocally(poiId, wasFavourite);
    }
  }

  void _setFavouriteLocally(String poiId, bool favourite) {
    _favouriteIds = favourite
        ? {..._favouriteIds, poiId}
        : ({..._favouriteIds}..remove(poiId));
    _rebuildPois();
    notifyListeners();
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }

  Future<void> getTodayForecast() async {
    final result = await _weatherRepository.getTodayForecast(
      location: LatLon(AppConstants.targetLat, AppConstants.targetLon),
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

    _pois = List.unmodifiable(pois);

    await updateShades();

    _rebuildPois();
    notifyListeners();
  }

  Future<void> updateShades() async {
    final shades = <String, bool?>{};
    for (final poi in _pois) {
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
    _shades = Map.unmodifiable(shades);

    _rebuildPois();
    notifyListeners();
  }
}
