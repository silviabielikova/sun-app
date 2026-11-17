import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test_project/core/config/constants.dart';
import 'package:flutter_test_project/features/auth/data/auth_repository.dart';
import 'package:flutter_test_project/features/favourite/data/favourites_repository.dart';
import 'package:flutter_test_project/features/weather/data/weather_repository.dart';
import 'package:flutter_test_project/features/weather/model/weather_forecast.dart';
import 'package:flutter_test_project/types/lat_lon.dart';

import '../../../../types/result.dart';
import '../../../poi/data/poi_repository.dart';
import '../../../poi/model/poi.dart';
import '../../../poi_with_status/domain/filter_pois_use_case.dart';
import '../../../poi_with_status/domain/get_pois_with_status_use_case.dart';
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
    required FilterPoisUseCase filterPois,
    required GetPoisWithStatusUseCase getPoisWithStatus,
  }) : _poiRepository = poiRepository,
       _shadeService = shadeService,
       _weatherRepository = weatherRepository,
       _authRepository = authRepository,
       _favouritesRepository = favouritesRepository,
       _filterPois = filterPois,
       _getPoisWithStatus = getPoisWithStatus {
    _favouritesSubscription = _favouritesRepository.changes.listen(
      _onFavouritesChanged,
    );
  }

  final PoiRepository _poiRepository;
  final ShadeService _shadeService;
  final WeatherRepository _weatherRepository;
  final AuthRepository _authRepository;
  final FavouritesRepository _favouritesRepository;
  final FilterPoisUseCase _filterPois;
  final GetPoisWithStatusUseCase _getPoisWithStatus;

  static const _timeCommitDelay = Duration(milliseconds: 100);
  static const _poiFetchDelay = Duration(milliseconds: 300);
  Timer? _timeCommitTimer;
  Timer? _poiFetchTimer;
  StreamSubscription<Set<String>>? _favouritesSubscription;

  TimeOfDay _selectedTime = const TimeOfDay(hour: 11, minute: 0);
  TimeOfDay _committedTime = const TimeOfDay(hour: 11, minute: 0);

  List<POI> _pois = const [];
  List<PoiWithStatus> _allPoisWithStatus = const [];
  List<PoiWithStatus> _filteredPoisWithStatus = const [];
  PoiWithStatusFilter _filter = const PoiWithStatusFilter(
    poiTypes: [],
    favouritesOnly: false,
    outdoorSeatingOnly: false,
    sunExposureFilter: SunExposureFilter.wherever,
  );
  int _fetchId = 0;

  String? _selectedPoiId;

  WeatherForecast? _weather;

  TimeOfDay get selectedTime => _selectedTime;

  // TODO: hardcoded date
  DateTime get _committedDateTime =>
      DateTime(2026, 11, 15, _committedTime.hour, _committedTime.minute);

  String get shadeTileUrl => _shadeService.tileUrlTemplate(_committedDateTime);

  List<PoiWithStatus> get filteredPoisWithStatus => _filteredPoisWithStatus;

  PoiWithStatusFilter get filter => _filter;

  PoiWithStatus? get selectedPoiWithStatus =>
      _allPoisWithStatus.where((p) => p.poi.id == _selectedPoiId).firstOrNull;

  WeatherForecast? get weather => _weather;

  bool get isLoggedIn => _authRepository.currentUser != null;

  bool isFavourite(String poiId) => _favouritesRepository.isFavourite(poiId);

  void setTime(TimeOfDay time) {
    if (time == _selectedTime) return;
    _selectedTime = time;
    notifyListeners();

    _timeCommitTimer?.cancel();
    _timeCommitTimer = Timer(_timeCommitDelay, () {
      if (time == _committedTime) return;
      _committedTime = time;
      notifyListeners();
      _refreshShades();
    });
  }

  void updateFilter(PoiWithStatusFilter newFilter) {
    _filter = newFilter;
    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    _filteredPoisWithStatus = List.unmodifiable(
      _filterPois(_allPoisWithStatus, _filter),
    );
  }

  void selectPoi(String id) {
    _selectedPoiId = id;
    notifyListeners();
  }

  void clearSelection() {
    _selectedPoiId = null;
    notifyListeners();
  }

  Future<void> toggleFavourite(String poiId) async {
    final result = await _favouritesRepository.toggle(poiId);

    if (result is Error<void>) {
      debugPrint('Toggling favourite failed: ${result.error}');
    }
  }

  void _onFavouritesChanged(Set<String> _) {
    _allPoisWithStatus = List.unmodifiable(
      _allPoisWithStatus.map(
        (p) => PoiWithStatus(
          poi: p.poi,
          isFavourite: _favouritesRepository.isFavourite(p.poi.id),
          isInShade: p.isInShade,
        ),
      ),
    );
    _applyFilter();
    notifyListeners();
  }

  Future<List<PoiWithStatus>> getFavouritePois() async {
    final ids = _favouritesRepository.ids;
    if (ids.isEmpty) return const [];

    final result = await _poiRepository.getPoisByIds(ids);

    switch (result) {
      case Ok<List<POI>>():
        return _getPoisWithStatus(result.value, _committedDateTime);
      case Error<List<POI>>():
        debugPrint('Favourite POIs fetch failed: ${result.error}');
        return const [];
    }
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
    }
  }

  void fetchAndUpdatePOIs({
    required double south,
    required double west,
    required double north,
    required double east,
  }) {
    _poiFetchTimer?.cancel();
    _poiFetchTimer = Timer(_poiFetchDelay, () {
      _fetchPois(south: south, west: west, north: north, east: east);
    });
  }

  Future<void> _fetchPois({
    required double south,
    required double west,
    required double north,
    required double east,
  }) async {
    final id = ++_fetchId;

    final result = await _poiRepository.getPoisInBounds(
      south: south,
      west: west,
      north: north,
      east: east,
    );

    if (id != _fetchId) return;

    final List<POI> fetched;
    switch (result) {
      case Ok<List<POI>>():
        fetched = result.value;
      case Error<List<POI>>():
        debugPrint('POI fetch failed: ${result.error}');
        return;
    }
    final pois = List<POI>.unmodifiable(fetched);

    final dateTime = _committedDateTime;
    final withStatus = await _getPoisWithStatus(pois, dateTime);
    if (id != _fetchId) return;

    if (dateTime != _committedDateTime) {
      _pois = pois;
      await _refreshShades();
      return;
    }

    _publish(pois, withStatus);
  }

  Future<void> _refreshShades() async {
    final pois = _pois;
    final dateTime = _committedDateTime;

    final withStatus = await _getPoisWithStatus(pois, dateTime);
    if (!identical(pois, _pois) || dateTime != _committedDateTime) return;

    _publish(pois, withStatus);
  }

  void _publish(List<POI> pois, List<PoiWithStatus> withStatus) {
    _pois = pois;
    _allPoisWithStatus = List.unmodifiable(withStatus);
    _applyFilter();
    notifyListeners();
  }

  @override
  void dispose() {
    _timeCommitTimer?.cancel();
    _poiFetchTimer?.cancel();
    _favouritesSubscription?.cancel();
    super.dispose();
  }
}
