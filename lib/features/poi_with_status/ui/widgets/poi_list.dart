import 'package:flutter/material.dart';

import '../../../poi/ui/extensions/poi_ui.dart';
import '../../model/poi_with_status.dart';

class PoiList extends StatelessWidget {
  const PoiList({super.key, required this.pois, required this.onPoiTap});

  final List<PoiWithStatus> pois;
  final ValueChanged<PoiWithStatus> onPoiTap;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: pois.length,
      itemBuilder: (_, i) {
        final item = pois[i];
        return ListTile(
          title: Text(item.poi.displayName),
          onTap: () => onPoiTap(item),
        );
      },
    );
  }
}
