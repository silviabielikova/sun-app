import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/ui/extensions/poi_type_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../model/area/park_poi.dart';
import '../../model/poi.dart';
import '../../model/point/food_venue.dart';
import '../widgets/food_venue_detail_body.dart';
import '../widgets/park_poi_detail_body.dart';
import '../widgets/poi_detail_body.dart';

extension POIUI on POI {
  String displayName(AppLocalizations l10n) {
    final n = name?.trim();
    return (n == null || n.isEmpty) ? type.displayName(l10n) : n;
  }

  Widget buildDetailWidget() => switch (this) {
    FoodVenuePOI foodVenue => FoodVenueDetailBody(poi: foodVenue),
    ParkPOI park => ParkPoiDetailBody(park: park),
    POI() => const PoiDetailBody(attributes: []),
  };
}