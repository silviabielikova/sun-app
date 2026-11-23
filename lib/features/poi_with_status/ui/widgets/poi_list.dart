import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../poi/ui/extensions/poi_type_ui.dart';
import '../../../poi/ui/extensions/poi_ui.dart';
import '../../model/poi_with_status.dart';

class _SunShadeIcon extends StatelessWidget {
  const _SunShadeIcon({required this.isInShade});

  final bool? isInShade;

  @override
  Widget build(BuildContext context) {
    final (icon, color, label) = switch (isInShade) {
      true => (Icons.cloud_outlined, Colors.blueGrey, 'In the shade'),
      false => (Icons.wb_sunny, Colors.orange, 'In the sun'),
      null => (Icons.help_outline, Colors.grey, 'Sun status unknown'),
    };

    return Tooltip(
      message: label,
      child: Icon(icon, color: color, size: 20),
    );
  }
}

class PoiList extends StatelessWidget {
  const PoiList({super.key, required this.pois, required this.onPoiTap});

  final List<PoiWithStatus> pois;
  final ValueChanged<PoiWithStatus> onPoiTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: pois.length,
      itemBuilder: (_, i) {
        final item = pois[i];
        return ListTile(
          leading: Image.asset(
            item.poi.type.icon.iconAssetPath,
            width: 20,
            height: 20,
          ),
          title: Text(item.poi.displayName(l10n)),
          trailing: _SunShadeIcon(isInShade: item.isInShade),
          onTap: () => onPoiTap(item),
        );
      },
    );
  }
}
