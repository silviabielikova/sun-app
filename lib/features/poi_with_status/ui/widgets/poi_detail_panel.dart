import 'package:flutter/material.dart';

import '../../../../shared/widgets/bottom_panel.dart';
import '../../../../shared/widgets/pinned_header_panel.dart';
import '../../model/poi_with_status.dart';
import '../../../poi/ui/extensions/poi_ui.dart';
import '../../../poi/ui/widgets/poi_detail_header.dart';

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
    final item = poiWithStatus;

    return BottomPanel(
      contentKey: item?.id,
      onClose: onClose,
      child: item == null
          ? null
          : PinnedHeaderPanel(
              key: ValueKey(item.id),
              spacing: 10,
              header: PoiDetailHeader(
                poi: item.poi,
                isFavourite: item.isFavourite,
                onFavouritePressed: onFavouritePressed,
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 0,
                    horizontal: 14,
                  ),
                  child: item.poi.detailBodyWidget(),
                ),
              ],
            ),
    );
  }
}
