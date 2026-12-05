import 'package:flutter/material.dart';

import '../../../../core/theme/feature_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../poi/ui/extensions/poi_type_ui.dart';
import '../../../poi/ui/extensions/poi_ui.dart';
import '../../../shadow/model/sun_exposure.dart';
import '../../../shadow/ui/extensions/sun_exposure_ui.dart';
import '../../model/poi_with_status.dart';

class _PoiExposureBadge extends StatelessWidget {
  const _PoiExposureBadge({
    required this.icon,
    required this.exposure,
  });

  static const double _size = 36;
  static const double _iconSize = 20;

  final IconData icon;
  final SunExposure exposure;

  @override
  Widget build(BuildContext context) {
    final colors = context.featureColors;
    final l10n = AppLocalizations.of(context)!;
    final isPartly = exposure == SunExposure.partlyShaded;

    return Tooltip(
      message: exposure.displayName(l10n),
      child: Container(
        width: _size,
        height: _size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isPartly ? null : exposure.color(colors),
          gradient: isPartly ? colors.partlyShadedGradient : null,
          border: Border.all(
            color: colors.markerOutline,
            width: 1.5,
          ),
        ),
        child: Icon(
          icon,
          size: _iconSize,
          color: colors.onSunShade,
        ),
      ),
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
          leading: _PoiExposureBadge(
            icon: item.poi.type.icon,
            exposure: item.sunExposure,
          ),
          title: Text(item.poi.displayName(l10n)),
          onTap: () => onPoiTap(item),
        );
      },
    );
  }
}
