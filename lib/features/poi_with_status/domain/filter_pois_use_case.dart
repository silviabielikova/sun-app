import '../../poi/model/point/food_venue.dart';
import '../model/poi_with_status.dart';
import '../model/poi_with_status_filter.dart';

class FilterPoisUseCase {
  List<PoiWithStatus> call(
    List<PoiWithStatus> pois,
    PoiWithStatusFilter filter,
  ) {
    return pois
        .where((p) {
          final poi = p.poi;

          if (filter.poiTypes.isNotEmpty &&
              !filter.poiTypes.contains(poi.type)) {
            return false;
          }
          if (filter.favouritesOnly && !p.isFavourite) return false;

          if (filter.outdoorSeatingOnly &&
              poi is FoodVenuePOI &&
              poi.hasOutdoorSeating != true) {
            return false;
          }

          final targetExposure = filter.sunExposure;
          if (targetExposure != null && p.sunExposure != targetExposure) {
            return false;
          }

          return true;
        })
        .toList(growable: false);
  }
}
