import 'package:flutter_test_project/features/poi/ui/extensions/poi_type_ui.dart';

import '../../model/poi.dart';

extension POIUI on POI {
  String get displayName {
    final n = name?.trim();
    return (n == null || n.isEmpty) ? type.displayName : n;
  }
}