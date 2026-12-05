import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/shadow/ui/sun_exposure_filter.dart';
import 'package:flutter_test_project/shared/widgets/content_padding.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../poi/ui/widgets/poi_type_filter.dart';
import '../../model/poi_with_status_filter.dart';

class PoiFilterPanel extends StatelessWidget {
  const PoiFilterPanel({
    required this.filter,
    required this.onFilterChanged,
    super.key,
  });

  final PoiWithStatusFilter filter;
  final ValueChanged<PoiWithStatusFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ContentPadding(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildResetButton(l10n),
          const SizedBox(height: 10),
          SunExposureFilter(
            selected: filter.sunExposure,
            onChanged: (picked) => onFilterChanged(
              filter.copyWith(
                sunExposure: picked,
                clearSunExposure: picked == null,
              ),
            ),
          ),
          SwitchListTile(
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(l10n.filterFavouritesOnly),
            value: filter.favouritesOnly,
            onChanged: (value) =>
                onFilterChanged(filter.copyWith(favouritesOnly: value)),
          ),
          PoiTypeFilter(
            selectedTypes: filter.poiTypes,
            onTypesChanged: (updatedTypes) =>
                onFilterChanged(filter.copyWith(poiTypes: updatedTypes)),
            outdoorSeatingOnly: filter.outdoorSeatingOnly,
            onOutdoorSeatingChanged: (value) =>
                onFilterChanged(filter.copyWith(outdoorSeatingOnly: value)),
          ),
        ],
      ),
    );
  }

  Widget _buildResetButton(AppLocalizations l10n) {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        icon: const Icon(Icons.restart_alt, size: 18),
        label: Text(l10n.filterResetAll),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: () => onFilterChanged(
          const PoiWithStatusFilter(
            poiTypes: [],
            favouritesOnly: false,
            outdoorSeatingOnly: false,
            sunExposure: null,
          ),
        ),
      ),
    );
  }
}
