import 'package:flutter_test_project/features/poi/model/poi_type.dart';

import '../../../types/result.dart';
import '../model/poi.dart';

abstract class PoiRepository {
  Future<Result<List<POI>>> getPoisInBounds({
    required double south,
    required double west,
    required double north,
    required double east,
    Set<POIType> types = const {
      POIType.restaurant,
      POIType.cafe,
      POIType.park,
    },
  });

  Future<Result<List<POI>>> getPoisByIds(Set<String> ids);
}
