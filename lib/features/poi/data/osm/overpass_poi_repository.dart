import 'package:flutter_test_project/features/poi/data/osm/overpass_service.dart';
import 'package:flutter_test_project/features/poi/data/osm/poi_from_overpass_builder.dart';

import '../../../../types/result.dart';
import '../../model/poi.dart';
import '../../model/poi_type.dart';
import '../poi_repository.dart';
import 'osm_constants.dart';

class OverpassPoiRepository implements PoiRepository {
  OverpassPoiRepository({required OverpassService service})
    : _service = service;

  final OverpassService _service;

  static const _osmFilters = {
    POIType.restaurant: (OsmKey.amenity, OsmValue.restaurant),
    POIType.cafe: (OsmKey.amenity, OsmValue.cafe),
    POIType.park: (OsmKey.leisure, OsmValue.park),
    POIType.bar: (OsmKey.amenity, OsmValue.bar),
  };

  @override
  Future<Result<List<POI>>> getPoisInBounds({
    required double south,
    required double west,
    required double north,
    required double east,
    Set<POIType> types = const {POIType.restaurant, POIType.cafe, POIType.park},
  }) async {
    final boundingBox = '$south,$west,$north,$east';
    final filters = [for (final t in types) _osmFilters[t]!];

    final statements = [
      for (final (key, value) in filters) ...[
        'node["$key"="$value"]($boundingBox);',
        'way["$key"="$value"]($boundingBox);',
      ],
    ].join();
    final query =
        '[out:json][timeout:25];($statements);out tags center geom qt;';

    final result = await _service.execute(query);

    return switch (result) {
      Ok(:final value) => Result<List<POI>>.ok(
        value.map(_buildPoi).whereType<POI>().toList(),
      ),
      Error(:final error) => Result<List<POI>>.error(error),
    };
  }

  POI? _buildPoi(Map<String, dynamic> element) {
    const builder = PoiFromOverpassBuilder();
    return builder.buildPoi(element);
  }
}
