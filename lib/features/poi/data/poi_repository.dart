import 'package:flutter_test_project/types/geo_bounds.dart';

import '../../../types/result.dart';
import '../model/poi.dart';

abstract class PoiRepository {
  Future<Result<List<POI>>> getPoisInBounds(GeoBounds bounds);

  Future<Result<List<POI>>> getPoisByIds(Set<String> ids);
}
