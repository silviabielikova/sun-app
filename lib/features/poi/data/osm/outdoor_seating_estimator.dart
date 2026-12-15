import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:turf/turf.dart' as turf;

import '../../../../types/lat_lon.dart';
import '../../model/area/outdoor_seating_poi.dart';
import '../../model/point/food_venue.dart';
import 'osm_constants.dart';

class OutdoorSeatingEstimator {
  const OutdoorSeatingEstimator();

  static const _facadeOffsetMeters = 7.0;
  static const _streetGapRatio = 0.8;
  static const _maxStreetDistMeters = 25.0;
  static const _minStreetDistMeters = 1.5;
  static const _maxExplicitOutdoorSeatingMeters = 15.0;

  List<FoodVenuePOI> enrich({
    required List<FoodVenuePOI> foodVenues,
    required List<OutdoorSeatingPOI> outdoorSeatings,
    required List<Map<String, dynamic>> elements,
  }) {
    if (foodVenues.isEmpty) return foodVenues;

    final streets = _extractStreets(elements);

    return [
      for (final foodVenue in foodVenues)
        if (foodVenue.hasOutdoorSeating == true)
          _enrichVenue(foodVenue, outdoorSeatings, streets)
        else
          foodVenue,
    ];
  }

  FoodVenuePOI _enrichVenue(
    FoodVenuePOI venue,
    List<OutdoorSeatingPOI> outdoorSeatings,
    List<turf.LineString> streets,
  ) {
    final venuePt = _point(venue.position);
    final label = venue.name ?? venue.id;

    final closestOutdoorSeating = _findClosestOutdoorSeating(
      venuePt,
      outdoorSeatings,
    );
    if (closestOutdoorSeating != null) {
      debugPrint(
        '[OutdoorSeating] "$label" -> linked real outdoor seating ${closestOutdoorSeating.outdoorSeating.id} '
        '(${closestOutdoorSeating.distanceMeters.toStringAsFixed(1)}m away)',
      );
      return venue.copyWith(
        outdoorSeating: closestOutdoorSeating.outdoorSeating,
      );
    }

    final estimated = _estimateStreetSidePosition(venuePt, streets, label);
    if (estimated != null) {
      return venue.copyWith(estimatedOutdoorSeatingPosition: estimated);
    }

    return venue;
  }

  ({OutdoorSeatingPOI outdoorSeating, double distanceMeters})?
  _findClosestOutdoorSeating(
    turf.Point venuePt,
    List<OutdoorSeatingPOI> outdoorSeatings,
  ) {
    OutdoorSeatingPOI? closest;
    var minDistance = _maxExplicitOutdoorSeatingMeters;

    for (final outdoorSeating in outdoorSeatings) {
      final distance = turf
          .distance(venuePt, _point(outdoorSeating.position), turf.Unit.meters)
          .toDouble();
      if (distance <= minDistance) {
        minDistance = distance;
        closest = outdoorSeating;
      }
    }

    return closest == null
        ? null
        : (outdoorSeating: closest, distanceMeters: minDistance);
  }

  LatLon? _estimateStreetSidePosition(
    turf.Point venuePt,
    List<turf.LineString> streets,
    String label,
  ) {
    turf.Point? nearestStreetPt;
    var minStreetDist = _maxStreetDistMeters;

    for (final street in streets) {
      final snapped = turf.nearestPointOnLine(
        street,
        venuePt,
        turf.Unit.meters,
      );
      final dist = (snapped.properties?['dist'] as num?)?.toDouble();
      if (dist != null && dist < minStreetDist && snapped.geometry != null) {
        minStreetDist = dist;
        nearestStreetPt = snapped.geometry;
      }
    }

    if (nearestStreetPt == null || minStreetDist < _minStreetDistMeters) {
      return null;
    }

    final stepMeters = math.min(
      _facadeOffsetMeters,
      minStreetDist * _streetGapRatio,
    );
    final bearing = turf.bearing(venuePt, nearestStreetPt);
    final outdoorSeatingPt = turf.destination(
      venuePt,
      stepMeters,
      bearing,
      turf.Unit.meters,
    );

    final estimated = _latLon(outdoorSeatingPt.coordinates);
    debugPrint(
      '[OutdoorSeating] "$label" -> estimated (+${stepMeters.toStringAsFixed(1)}m toward street): $estimated',
    );
    return estimated;
  }

  List<turf.LineString> _extractStreets(List<Map<String, dynamic>> elements) {
    final streets = <turf.LineString>[];
    for (final element in elements) {
      if (element[OsmKey.type] != OsmElement.way) continue;
      final tags = element[OsmKey.tags] as Map<String, dynamic>?;
      final geom = element[OsmKey.geometry] as List?;
      if (tags == null || geom == null || geom.length < 2) continue;

      if (tags.containsKey(OsmKey.highway)) {
        streets.add(
          turf.LineString(
            coordinates: [
              for (final pt in geom)
                turf.Position(
                  (pt[OsmKey.lon] as num).toDouble(),
                  (pt[OsmKey.lat] as num).toDouble(),
                ),
            ],
          ),
        );
      }
    }
    return streets;
  }

  turf.Point _point(LatLon p) =>
      turf.Point(coordinates: turf.Position(p.longitude, p.latitude));

  LatLon _latLon(turf.Position p) => LatLon(p.lat.toDouble(), p.lng.toDouble());
}
