import 'package:flutter/material.dart';

import '../../../../shared/widgets/bottom_panel.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../poi_detail_factory.dart';

class PoiDetailPanel extends StatefulWidget {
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
  State<PoiDetailPanel> createState() => _PoiDetailPanelState();
}

class _PoiDetailPanelState extends State<PoiDetailPanel> {
  final Map<String, ScrollController> _controllers = {};

  ScrollController _controllerFor(String id) =>
      _controllers.putIfAbsent(id, ScrollController.new);

  @override
  void didUpdateWidget(covariant PoiDetailPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldId = oldWidget.poiWithStatus?.id;
    final newId = widget.poiWithStatus?.id;
    if (oldId != null && oldId != newId) {
      final oldController = _controllers.remove(oldId);
      Future.delayed(const Duration(milliseconds: 300), () {
        oldController?.dispose();
      });
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final poi = widget.poiWithStatus;
    final controller = poi == null ? null : _controllerFor(poi.id);

    return BottomPanel(
      contentKey: poi?.id,
      onClose: widget.onClose,
      child: poi == null
          ? null
          : Scrollbar(
              key: ValueKey(poi.id),
              controller: controller,
              thumbVisibility: false,
              child: SingleChildScrollView(
                controller: controller,
                padding: EdgeInsets.only(
                  right: 12,
                  bottom: MediaQuery.paddingOf(context).bottom,
                ),
                child: buildPoiDetail(
                  poi,
                  onFavouritePressed: widget.onFavouritePressed,
                ),
              ),
            ),
    );
  }
}
