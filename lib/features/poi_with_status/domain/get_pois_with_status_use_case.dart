import '../../../types/result.dart';
import '../../favourite/data/favourites_repository.dart';
import '../../poi/model/poi.dart';
import '../../shadow/data/shade_service.dart';
import '../model/poi_with_status.dart';

class GetPoisWithStatusUseCase {
  GetPoisWithStatusUseCase({
    required ShadeService shadeService,
    required FavouritesRepository favouritesRepository,
  }) : _shade = shadeService,
       _favs = favouritesRepository;

  final ShadeService _shade;
  final FavouritesRepository _favs;

  Future<List<PoiWithStatus>> call(List<POI> pois, DateTime dateTime) async {
    final shades = await _fetchShades(pois, dateTime);

    return [
      for (var i = 0; i < pois.length; i++)
        PoiWithStatus(
          poi: pois[i],
          isFavourite: _favs.isFavourite(pois[i].id),
          isInShade: shades[i],
        ),
    ];
  }

  Future<List<bool?>> _fetchShades(List<POI> pois, DateTime dt) async {
    if (pois.isEmpty) return const [];

    final r = await _shade.isInShadeBatch(
      positions: pois.map((p) => p.position).toList(),
      dateTime: dt,
    );

    return switch (r) {
      Ok<List<bool?>>() => r.value,
      Error<List<bool?>>() => List<bool?>.filled(pois.length, null),
    };
  }
}
