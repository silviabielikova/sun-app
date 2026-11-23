import '../../../types/result.dart';
import '../../favourite/data/favourites_repository.dart';
import '../../poi/data/poi_repository.dart';
import '../../poi/model/poi.dart';
import '../../shadow/data/shade_service.dart';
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
    final shades = await _fetchShades(pois, dateTime);

    return [
      for (var i = 0; i < pois.length; i++)
        PoiWithStatus(
          poi: pois[i],
          isFavourite: _favouritesRepository.isFavourite(pois[i].id),
          isInShade: shades[i],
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
        return _poiRepository.getPoisInBounds(bounds: bounds);
    }
  }

  Future<List<bool?>> _fetchShades(List<POI> pois, DateTime dt) async {
    if (pois.isEmpty) return const [];

    final r = await _shadeService.isInShadeBatch(
      positions: pois.map((p) => p.position).toList(),
      dateTime: dt,
    );

    return switch (r) {
      Ok<List<bool?>>() => r.value,
      Error<List<bool?>>() => List<bool?>.filled(pois.length, null),
    };
  }
}