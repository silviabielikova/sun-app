import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test_project/core/config/constants.dart';
import 'package:flutter_test_project/features/auth/data/auth_repository.dart';
import 'package:flutter_test_project/features/favourite/data/favourites_repository.dart';
import 'package:flutter_test_project/features/weather/data/weather_repository.dart';
import 'package:flutter_test_project/features/weather/model/weather_forecast.dart';
import 'package:flutter_test_project/types/geo_bounds.dart';
import 'package:flutter_test_project/types/lat_lon.dart';

import '../../../../types/result.dart';
import '../../../poi_with_status/domain/filter_pois_use_case.dart';
import '../../../poi_with_status/domain/get_pois_with_status_use_case.dart';
import '../../../poi_with_status/model/poi_scope.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../../../poi_with_status/model/poi_with_status_filter.dart';
import '../../../poi_with_status/model/sun_exposure_filter.dart';
import '../../../shadow/data/shade_service.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required ShadeService shadeService,
    required WeatherRepository weatherRepository,
    required AuthRepository authRepository,
    required FavouritesRepository favouritesRepository,
    required FilterPoisUseCase filterPois,
    required GetPoisWithStatusUseCase getPoisWithStatus,
  }) : _shadeService = shadeService,
       _weatherRepository = weatherRepository,
       _authRepository = authRepository,
       _favouritesRepository = favouritesRepository,
       _filterPois = filterPois,
       _getPoisWithStatus = getPoisWithStatus {
    _selectedTime = now;
    _committedTime = now;
    _favouritesSubscription = _favouritesRepository.changes.listen(
      _onFavouritesChanged,
    );
  }

  final ShadeService _shadeService;
  final WeatherRepository _weatherRepository;
  final AuthRepository _authRepository;
  final FavouritesRepository _favouritesRepository;
  final FilterPoisUseCase _filterPois;
  final GetPoisWithStatusUseCase _getPoisWithStatus;

  static const _minAllPoisFetchZoom = 17.2;
  static const _minFavouritePoisFetchZoom = 13.0;
  static const _viewportPadding = 0.5;

  static const _timeCommitDelay = Duration(milliseconds: 400);
  static const _poiFetchDelay = Duration(milliseconds: 300);
  Timer? _timeCommitTimer;
  Timer? _poiFetchTimer;
  StreamSubscription<Set<String>>? _favouritesSubscription;

  late TimeOfDay _selectedTime;
  late TimeOfDay _committedTime;

  PoiScope _scope = const NoPois();
  List<PoiWithStatus> _allPoisWithStatus = const [];
  List<PoiWithStatus> _filteredPoisWithStatus = const [];
  PoiWithStatusFilter _filter = const PoiWithStatusFilter(
    poiTypes: [],
    favouritesOnly: false,
    outdoorSeatingOnly: false,
    sunExposureFilter: SunExposureFilter.wherever,
  );
  int _fetchId = 0;

  PoiWithStatus? _selectedPoi;

  WeatherForecast? _weather;

  TimeOfDay get now => const TimeOfDay(hour: 11, minute: 0);
  TimeOfDay get selectedTime => _selectedTime;

  // TODO: hardcoded date
  DateTime get _committedDateTime =>
      DateTime(2026, 9, 20, _committedTime.hour, _committedTime.minute);

  String get shadeTileUrl => _shadeService.tileUrlTemplate(_committedDateTime);

  List<PoiWithStatus> get filteredPoisWithStatus => _filteredPoisWithStatus;

  PoiWithStatusFilter get filter => _filter;

  PoiWithStatus? get selectedPoiWithStatus => _selectedPoi;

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

  Future<PoiWithStatus?> selectPoi(String id) async {
    final result = await _getPoisWithStatus.forId(id, _committedDateTime);

    switch (result) {
      case Ok<PoiWithStatus>(:final value):
        _selectedPoi = value;
        notifyListeners();
        return value;
      case Error<PoiWithStatus>(:final error):
        debugPrint('POI selection failed for $id: $error');
        return null;
    }
  }

  void clearSelection() {
    _selectedPoi = null;
    notifyListeners();
  }

  Future<void> toggleFavourite(String poiId) async {
    final result = await _favouritesRepository.toggle(poiId);

    if (result is Error<void>) {
      debugPrint('Toggling favourite failed: ${result.error}');
    }
  }

  void _onFavouritesChanged(Set<String> _) {
    if (_selectedPoi != null) {
      _selectedPoi = PoiWithStatus(
        poi: _selectedPoi!.poi,
        isFavourite: _favouritesRepository.isFavourite(_selectedPoi!.poi.id),
        isInShade: _selectedPoi!.isInShade,
      );
    }

    if (_scope is FavouritePois) {
      _reload();
      notifyListeners();
      return;
    }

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
    final result = await _getPoisWithStatus(
      const FavouritePois(),
      _committedDateTime,
    );

    switch (result) {
      case Ok<List<PoiWithStatus>>():
        return result.value;
      case Error<List<PoiWithStatus>>():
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

  void onViewportChanged(GeoBounds viewport, double zoom) {
    final newScope = _scopeFor(viewport, zoom);
    if (newScope == _scope) return;
    _scope = newScope;
    _reload();
  }

  PoiScope _scopeFor(GeoBounds viewport, double zoom) => switch (zoom) {
    < _minFavouritePoisFetchZoom => const NoPois(),
    < _minAllPoisFetchZoom => const FavouritePois(),
    _ => PoisInBounds(viewport.inflate(_viewportPadding)),
  };

  void _reload() {
    _poiFetchTimer?.cancel();

    if (_scope is NoPois) {
      _fetchId++;
      _publish(const []);
      return;
    }

    _poiFetchTimer = Timer(_poiFetchDelay, _fetchPois);
  }

  Future<void> _fetchPois() async {
    final id = ++_fetchId;
    final dateTime = _committedDateTime;

    final result = await _getPoisWithStatus(_scope, dateTime);
    if (id != _fetchId) return;

    final List<PoiWithStatus> withStatus;
    switch (result) {
      case Ok<List<PoiWithStatus>>():
        withStatus = result.value;
      case Error<List<PoiWithStatus>>():
        debugPrint('POI fetch failed: ${result.error}');
        return;
    }

    if (dateTime != _committedDateTime) {
      _allPoisWithStatus = List.unmodifiable(withStatus);
      await _refreshShades();
      return;
    }

    _publish(withStatus);
  }

  Future<void> _refreshShades() async {
    final id = _fetchId;
    final dateTime = _committedDateTime;
    final pois = _allPoisWithStatus.map((p) => p.poi).toList();

    final refreshed = await _getPoisWithStatus.forPois(pois, dateTime);
    if (id != _fetchId || dateTime != _committedDateTime) return;

    _publish(refreshed);
  }

  void _publish(List<PoiWithStatus> withStatus) {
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
