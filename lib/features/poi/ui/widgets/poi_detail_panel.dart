import 'package:flutter/material.dart';

import '../../../../shared/widgets/bottom_panel.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../poi_detail_factory.dart';

class PoiDetailPanel extends StatelessWidget {
  const PoiDetailPanel({
    super.key,
    required this.poiWithStatus,
    required this.onFavouritePressed,
    required this.onClose,
  });

  final PoiWithStatus? poiWithStatus;
  final VoidCallback onFavouritePressed;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return BottomPanel(
      contentKey: poiWithStatus?.id,
      onClose: onClose,
      child: poiWithStatus == null
          ? null
          : buildPoiDetail(
              poiWithStatus!,
              onFavouritePressed: onFavouritePressed,
            ),
    );
  }
}
