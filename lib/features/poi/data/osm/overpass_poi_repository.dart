import 'package:flutter_test_project/features/poi/data/osm/outdoor_seating_estimator.dart';
import 'package:flutter_test_project/features/poi/data/osm/overpass_service.dart';
import 'package:flutter_test_project/features/poi/data/osm/poi_from_overpass_builder.dart';
import 'package:flutter_test_project/types/geo_bounds.dart';

import '../../../../types/result.dart';
import '../../model/area/outdoor_seating_poi.dart';
import '../../model/poi.dart';
import '../../model/poi_type.dart';
import '../../model/point/food_venue.dart';
import '../poi_repository.dart';
import 'osm_constants.dart';

class OverpassPoiRepository implements PoiRepository {
  OverpassPoiRepository({required OverpassService service})
    : _service = service;

  final OverpassService _service;

  static const _queryTimeoutSeconds = 25;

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

  static String get _highwayStatement {
    final types = OsmValue.searchableHighways.join('|');
    return '["${OsmKey.highway}"~"^($types)\$"]["${OsmKey.area}"!="${OsmValue.areaYes}"]';
  }

  @override
  Future<Result<List<POI>>> getPoisInBounds(GeoBounds bounds) async {
    final amenities = <String>[];
    final leisures = <String>[];
    for (final (key, value) in _osmFilters.values) {
      if (key == OsmKey.amenity) amenities.add(value);
      if (key == OsmKey.leisure) leisures.add(value);
    }

    final statements = <String>[];
    if (amenities.isNotEmpty) {
      statements.add(
        '${OsmElement.nwr}["${OsmKey.amenity}"~"^(${amenities.join('|')})\$"];',
      );
    }
    if (leisures.isNotEmpty) {
      statements.add(
        '${OsmElement.nwr}["${OsmKey.leisure}"~"^(${leisures.join('|')})\$"];',
      );
    }
    if (statements.isEmpty) return const Result<List<POI>>.ok([]);

    statements.add('${OsmElement.way}$_highwayStatement;');

    final boundingBox =
        '${bounds.south},${bounds.west},${bounds.north},${bounds.east}';
    final query =
        '[out:json][timeout:$_queryTimeoutSeconds][bbox:$boundingBox];(${statements.join('')});out tags center geom qt;';

    final result = await _service.execute(query);

    return switch (result) {
      Ok(:final value) => Result<List<POI>>.ok(_mapAndEnrich(value)),
      Error(:final error) => Result<List<POI>>.error(error),
    };
  }

  @override
  Future<Result<List<POI>>> getPoisByIds(Set<String> ids) async {
    final idsByType = <String, List<String>>{};

    for (final id in ids) {
      final parts = id.split('/');
      if (parts.length != 2 || !OsmElement.primitives.contains(parts[0])) {
        continue;
      }
      (idsByType[parts[0]] ??= []).add(parts[1]);
    }

    if (idsByType.isEmpty) return const Result<List<POI>>.ok([]);

    final statements = idsByType.entries
        .map((e) => '${e.key}(id:${e.value.join(',')});')
        .join();

    final query =
        '[out:json][timeout:$_queryTimeoutSeconds];($statements)->.venues;'
        '(.venues;'
        '${OsmElement.nwr}(around.venues:25)["${OsmKey.leisure}"="${OsmValue.outdoorSeating}"];'
        '${OsmElement.way}(around.venues:25)$_highwayStatement;'
        ');out tags center geom qt;';

    final result = await _service.execute(query);

    return switch (result) {
      Ok(:final value) => Result<List<POI>>.ok(
        _mapAndEnrich(value, onlyIds: ids),
      ),
      Error(:final error) => Result<List<POI>>.error(error),
    };
  }

  List<POI> _mapAndEnrich(
    List<Map<String, dynamic>> elements, {
    Set<String>? onlyIds,
  }) {
    final pois = const PoiFromOverpassBuilder().buildAll(elements);
    final enrichedVenues = const OutdoorSeatingEstimator().enrich(
      venues: pois.whereType<FoodVenuePOI>().toList(),
      outdoorSeatings: pois.whereType<OutdoorSeatingPOI>().toList(),
      elements: elements,
    );

    final enrichedById = {for (final v in enrichedVenues) v.id: v};

    return [
      for (final poi in pois)
        if (onlyIds == null || onlyIds.contains(poi.id))
          enrichedById[poi.id] ?? poi,
    ];
  }
}
