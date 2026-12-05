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
        segments: [
          for (final exposure in _options)
            ButtonSegment(
              value: exposure,
              label: Text(exposure.displayName(l10n)),
              icon: Icon(exposure.icon, size: _iconSize),
            ),
        ],
        selected: {?selected},
        emptySelectionAllowed: true,
        onSelectionChanged: (selection) => onChanged(selection.firstOrNull),
      ),
    );
  }
}
