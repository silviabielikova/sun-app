import 'package:flutter/material.dart';

import '../../../../shared/widgets/bottom_panel.dart';
import '../../model/poi.dart';
import '../poi_detail_factory.dart';

class PoiDetailPanel extends StatelessWidget {
  const PoiDetailPanel({
    super.key,
    required this.poi,
    required this.isFavourite,
    required this.onFavouritePressed,
    required this.onClose,
  });

  final POI? poi;
  final bool isFavourite;
  final VoidCallback onFavouritePressed;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final poi = this.poi;

    return BottomPanel(
      contentKey: poi?.id,
      onClose: onClose,
      child: poi == null
          ? null
          : buildPoiDetail(
              poi,
              isFavourite: isFavourite,
              onFavouritePressed: onFavouritePressed,
            ),
    );
  }
}
