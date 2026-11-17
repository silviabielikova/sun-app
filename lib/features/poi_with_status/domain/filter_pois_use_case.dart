import '../../poi/model/point/food_venue.dart';
import '../model/poi_with_status.dart';
import '../model/poi_with_status_filter.dart';
import '../model/sun_exposure_filter.dart';

class FilterPoisUseCase {
  List<PoiWithStatus> call(
    List<PoiWithStatus> pois,
    PoiWithStatusFilter filter,
  ) {
    return pois
        .where((p) {
          if (filter.poiTypes.isNotEmpty &&
              !filter.poiTypes.contains(p.poi.type)) {
            return false;
          }
          if (filter.favouritesOnly && !p.isFavourite) return false;
          // TODO
          if (filter.outdoorSeatingOnly && (p.poi is! FoodVenuePOI)) return false;
          return switch (filter.sunExposureFilter) {
            SunExposureFilter.wherever => true,
            SunExposureFilter.inTheSun => p.isInShade == false,
            SunExposureFilter.inTheShade => p.isInShade == true,
          };
        })
        .toList(growable: false);
  }
}
