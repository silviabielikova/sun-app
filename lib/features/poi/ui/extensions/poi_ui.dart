import 'package:flutter_test_project/features/poi/ui/extensions/poi_type_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../model/poi.dart';

extension POIUI on POI {
  String displayName(AppLocalizations l10n) {
    final n = name?.trim();
    return (n == null || n.isEmpty) ? type.displayName(l10n) : n;
  }
}