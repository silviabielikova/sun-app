import 'package:flutter_test_project/features/poi/model/poi_category.dart';

import '../../../../l10n/app_localizations.dart';

extension POICategoryUi on POICategory {
  String displayName(AppLocalizations l10n) {
    switch (this) {
      case POICategory.foodVenues:
        return l10n.poiTypeCategoryFoodVenue;
      case POICategory.sport:
        return l10n.poiTypeCategorySport;
      case POICategory.outside:
        return l10n.poiTypeCategoryOutside;
    }
  }
}
