import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test_project/core/config/constants.dart';
import 'package:flutter_test_project/features/auth/data/auth_repository.dart';
import 'package:flutter_test_project/features/favourite/data/favourites_repository.dart';
import 'package:flutter_test_project/features/weather/data/weather_repository.dart';
import 'package:flutter_test_project/features/weather/model/weather_forecast.dart';
import 'package:flutter_test_project/types/geo_bounds.dart';
import 'package:flutter_test_project/types/lat_lon.dart';

import '../../../../shared/utils/debouncer.dart';
import '../../../../shared/utils/sun_times.dart';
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

  final _timeCommitDebouncer = Debouncer(const Duration(milliseconds: 400));
  final _poiFetchDebouncer = Debouncer(const Duration(milliseconds: 300));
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

  TimeOfDay get committedTime => _committedTime;

  String get shadeTileUrl => _shadeService.tileUrlTemplate(_committedDateTime);

  List<PoiWithStatus> get filteredPoisWithStatus => _filteredPoisWithStatus;

  PoiWithStatusFilter get filter => _filter;

  PoiWithStatus? get selectedPoiWithStatus => _selectedPoi;

  WeatherForecast? get weather => _weather;

  SunTimes get sunTimes => SunTimes.calculate(
    location: const LatLon(AppConstants.targetLat, AppConstants.targetLon),
    date: _committedDateTime,
  );

  bool get isNight => sunTimes.isNight(_committedDateTime);

  bool get isLoggedIn => _authRepository.currentUser != null;

  bool isFavourite(String poiId) => _favouritesRepository.isFavourite(poiId);

  void setTime(TimeOfDay time) {
    if (time == _selectedTime) return;
    _selectedTime = time;
    notifyListeners();

    _timeCommitDebouncer.debounce(() {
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
    final value = (await _getPoisWithStatus.forId(
      id,
      _committedDateTime,
    )).logAndGetOrNull('POI selection failed for $id');
    if (value == null) return null;

    _selectedPoi = value;
    notifyListeners();
    return value;
  }

  void clearSelection() {
    _selectedPoi = null;
    notifyListeners();
  }

  Future<void> toggleFavourite(String poiId) async {
    (await _favouritesRepository.toggle(
      poiId,
    )).logAndGetOrNull('Toggling favourite failed');
  }

  void _onFavouritesChanged(Set<String> favouriteIds) {
    if (_selectedPoi != null) {
      _selectedPoi = _selectedPoi!.copyWith(
        isFavourite: favouriteIds.contains(_selectedPoi!.poi.id),
      );
    }

    if (_scope is FavouritePois) {
      _reload();
      notifyListeners();
      return;
    }

    _publish(
      _allPoisWithStatus
          .map((p) => p.copyWith(isFavourite: favouriteIds.contains(p.poi.id)))
          .toList(),
    );
  }

  Future<List<PoiWithStatus>> getFavouritePois() async {
    final result = await _getPoisWithStatus(
      const FavouritePois(),
      _committedDateTime,
    );
    return result.logAndGetOrNull('Favourite POIs fetch failed') ?? const [];
  }

  Future<void> getTodayForecast() async {
    final forecast = (await _weatherRepository.getTodayForecast(
      location: LatLon(AppConstants.targetLat, AppConstants.targetLon),
    )).logAndGetOrNull('Weather forecast fetch failed');
    if (forecast == null) return;

    _weather = forecast;
    notifyListeners();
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
    _poiFetchDebouncer.cancel();

    if (_scope is NoPois) {
      _fetchId++;
      _publish(const []);
      return;
    }

    _poiFetchDebouncer.debounce(_fetchPois);
  }

  Future<void> _fetchPois() async {
    final id = ++_fetchId;
    final dateTime = _committedDateTime;

    final withStatus = (await _getPoisWithStatus(
      _scope,
      dateTime,
    )).logAndGetOrNull('POI fetch failed');
    if (id != _fetchId || withStatus == null) return;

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
    _timeCommitDebouncer.cancel();
    _poiFetchDebouncer.cancel();
    _favouritesSubscription?.cancel();
    super.dispose();
  }
}
