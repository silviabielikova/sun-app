import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../model/sun_exposure.dart';
import 'extensions/sun_exposure_ui.dart';

class SunExposureFilter extends StatelessWidget {
  const SunExposureFilter({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static const double _iconSize = 18;
  static const List<SunExposure> _options = [
    SunExposure.sunny,
    SunExposure.partlyShaded,
    SunExposure.shaded,
  ];

  final SunExposure? selected;
  final ValueChanged<SunExposure?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<SunExposure>(
        showSelectedIcon: false,
        segments: [
          for (final exposure in _options)
            ButtonSegment(
              value: exposure,
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(exposure.icon, size: _iconSize),
                    const SizedBox(width: 4),
                    Text(
                      exposure.displayName(l10n),
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ],
                ),
              ),
            ),
        ],
        selected: {?selected},
        emptySelectionAllowed: true,
        onSelectionChanged: (selection) => onChanged(selection.firstOrNull),
      ),
    );
  }
}
