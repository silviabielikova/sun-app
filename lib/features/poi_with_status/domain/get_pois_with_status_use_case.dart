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

  Future<List<PoiWithStatus>> call(List<POI> pois, DateTime dateTime) {
    return Future.wait(
      pois.map(
        (poi) async => PoiWithStatus(
          poi: poi,
          isFavourite: _favs.isFavourite(poi.id),
          isInShade: await _fetchShade(poi, dateTime),
        ),
      ),
    );
  }

  Future<bool?> _fetchShade(POI poi, DateTime dt) async {
    final r = await _shade.isInShade(position: poi.position, dateTime: dt);
    return switch (r) {
      Ok<bool>() => r.value,
      Error<bool>() => null,
    };
  }
}
