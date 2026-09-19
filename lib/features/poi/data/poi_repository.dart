import '../../../types/result.dart';
import '../model/poi.dart';

abstract class PoiRepository {
  Future<Result<List<POI>>> getPoisInBounds({
    required double south,
    required double west,
    required double north,
    required double east,
  });
}
