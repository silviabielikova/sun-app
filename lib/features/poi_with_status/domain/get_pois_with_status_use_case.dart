import '../../../types/lat_lon.dart';
import '../../../types/result.dart';
import '../../favourite/data/favourites_repository.dart';
import '../../poi/data/poi_repository.dart';
import '../../poi/model/area/area_poi.dart';
import '../../poi/model/poi.dart';
import '../../poi/model/point/food_venue.dart';
import '../../shadow/data/shade_service.dart';
import '../../shadow/model/sun_exposure.dart';
import '../model/poi_scope.dart';
import '../model/poi_with_status.dart';

class GetPoisWithStatusUseCase {
  GetPoisWithStatusUseCase({
    required PoiRepository poiRepository,
    required ShadeService shadeService,
    required FavouritesRepository favouritesRepository,
  }) : _poiRepository = poiRepository,
       _shadeService = shadeService,
       _favouritesRepository = favouritesRepository;

  final PoiRepository _poiRepository;
  final ShadeService _shadeService;
  final FavouritesRepository _favouritesRepository;

  Future<Result<List<PoiWithStatus>>> call(
    PoiScope scope,
    DateTime dateTime,
  ) async {
    final result = await _loadPois(scope);

    switch (result) {
      case Ok<List<POI>>():
        return Result.ok(await forPois(result.value, dateTime));
      case Error<List<POI>>():
        return Result.error(result.error);
    }
  }

  Future<List<PoiWithStatus>> forPois(List<POI> pois, DateTime dateTime) async {
    final exposures = await _fetchExposures(pois, dateTime);

    return [
      for (var i = 0; i < pois.length; i++)
        PoiWithStatus(
          poi: pois[i],
          isFavourite: _favouritesRepository.isFavourite(pois[i].id),
          sunExposure: exposures[i],
        ),
    ];
  }

  Future<Result<PoiWithStatus>> forId(String id, DateTime dateTime) async {
    final result = await _poiRepository.getPoisByIds({id});

    switch (result) {
      case Ok<List<POI>>(:final value):
        if (value.isEmpty) {
          return Result.error(Exception('POI not found: $id'));
        }
        final withStatus = await forPois(value, dateTime);
        return Result.ok(withStatus.first);
      case Error<List<POI>>(:final error):
        return Result.error(error);
    }
  }

  Future<Result<List<POI>>> _loadPois(PoiScope scope) async {
    switch (scope) {
      case NoPois():
        return const Result.ok(<POI>[]);
      case FavouritePois():
        final ids = _favouritesRepository.ids;
        if (ids.isEmpty) return const Result.ok(<POI>[]);
        return _poiRepository.getPoisByIds(ids);
      case PoisInBounds(:final bounds):
        return _poiRepository.getPoisInBounds(bounds);
    }
  }

  List<LatLon>? _validPolygonOf(POI poi) {
    final area = switch (poi) {
      AreaPOI a => a,
      FoodVenuePOI(:final outdoorSeating) => outdoorSeating,
      _ => null,
    };

    final poly = area?.polygon;
    return (poly != null && poly.length >= 3) ? poly : null;
  }

  LatLon _shadePointOf(POI poi) => switch (poi) {
    FoodVenuePOI venue =>
    venue.outdoorSeating?.position ??
        venue.anchorPosition,
    _ => poi.position,
  };

  Future<List<SunExposure>> _fetchExposures(List<POI> pois, DateTime dt) async {
    if (pois.isEmpty) return const [];

    final pointIndices = <int>[];
    final pointPositions = <LatLon>[];
    final polygonIndices = <int>[];
    final polygonFutures = <Future<Result<double>>>[];

    for (var i = 0; i < pois.length; i++) {
      final poi = pois[i];
      final poly = _validPolygonOf(poi);
      if (poly != null) {
        polygonIndices.add(i);
        polygonFutures.add(
          _shadeService.getPolygonShade(polygon: poly, dateTime: dt),
        );
      } else {
        pointIndices.add(i);
        pointPositions.add(_shadePointOf(poi));
      }
    }

    final (pointResult, polygonResults) = await (
      pointPositions.isEmpty
          ? Future.value(const Result.ok(<bool?>[]))
          : _shadeService.isInShadeBatch(
              positions: pointPositions,
              dateTime: dt,
            ),
      Future.wait(polygonFutures),
    ).wait;

    final pointShades =
        pointResult.logAndGetOrNull('Shade check failed') ??
        List<bool?>.filled(pointPositions.length, null);

    final merged = List<SunExposure>.filled(pois.length, SunExposure.unknown);
    for (var i = 0; i < pointIndices.length; i++) {
      merged[pointIndices[i]] = SunExposure.fromShade(pointShades[i]);
    }
    for (var i = 0; i < polygonIndices.length; i++) {
      final fraction = polygonResults[i].logAndGetOrNull(
        'Polygon shade check failed',
      );
      merged[polygonIndices[i]] = SunExposure.fromShadeFraction(fraction);
    }

    return merged;
  }
}
