import 'package:flutter_test_project/features/poi/data/osm/overpass_service.dart';
import 'package:flutter_test_project/features/poi/data/osm/poi_from_overpass_builder.dart';
import 'package:flutter_test_project/types/geo_bounds.dart';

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
    required GeoBounds bounds,
    Set<POIType>? types,
  }) async {
    final activeTypes = types ?? POIType.values;

    final amenities = <String>[];
    final leisures = <String>[];
    for (final type in activeTypes) {
      if (_osmFilters[type] case (final key, final value)) {
        if (key == OsmKey.amenity) amenities.add(value);
        if (key == OsmKey.leisure) leisures.add(value);
      }
    }

    final statements = <String>[];
    if (amenities.isNotEmpty) {
      statements.add('nwr["${OsmKey.amenity}"~"^(${amenities.join('|')})\$"];');
    }
    if (leisures.isNotEmpty) {
      statements.add('nwr["${OsmKey.leisure}"~"^(${leisures.join('|')})\$"];');
    }
    if (statements.isEmpty) return const Result<List<POI>>.ok([]);

    final boundingBox =
        '${bounds.south},${bounds.west},${bounds.north},${bounds.east}';
    final query =
        '[out:json][timeout:25][bbox:$boundingBox];(${statements.join('')});out tags center geom qt;';

    final result = await _service.execute(query);

    return switch (result) {
      Ok(:final value) => Result<List<POI>>.ok(
        value.map(_buildPoi).whereType<POI>().toList(),
      ),
      Error(:final error) => Result<List<POI>>.error(error),
    };
  }

  @override
  Future<Result<List<POI>>> getPoisByIds(Set<String> ids) async {
    const validTypes = {'node', 'way', 'relation'};
    final idsByType = <String, List<String>>{};

    for (final id in ids) {
      final parts = id.split('/');
      if (parts.length != 2 || !validTypes.contains(parts[0])) continue;
      (idsByType[parts[0]] ??= []).add(parts[1]);
    }

    if (idsByType.isEmpty) return const Result<List<POI>>.ok([]);

    final statements = idsByType.entries
        .map((e) => '${e.key}(id:${e.value.join(',')});')
        .join();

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
