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
    POIType.pub: (OsmKey.amenity, OsmValue.pub),
    POIType.bar: (OsmKey.amenity, OsmValue.bar),
    POIType.fastFood: (OsmKey.amenity, OsmValue.fastFood),
    POIType.bench: (OsmKey.amenity, OsmValue.bench),
    POIType.park: (OsmKey.leisure, OsmValue.park),
    POIType.playground: (OsmKey.leisure, OsmValue.playground),
    POIType.pitch: (OsmKey.leisure, OsmValue.pitch),
    POIType.fitnessStation: (OsmKey.leisure, OsmValue.fitnessStation),
    POIType.outdoorSeating: (OsmKey.leisure, OsmValue.outdoorSeating),
  };

  @override
  Future<Result<List<POI>>> getPoisInBounds({
    required double south,
    required double west,
    required double north,
    required double east,
    Set<POIType>? types,
  }) async {
    final boundingBox = '$south,$west,$north,$east';

    final statements = [
      for (final type in types ?? POIType.values)
        if (_osmFilters[type] case (final key, final value))
          'node["$key"="$value"]($boundingBox);way["$key"="$value"]($boundingBox);',
    ].join();

    if (statements.isEmpty) return const Result<List<POI>>.ok([]);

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
