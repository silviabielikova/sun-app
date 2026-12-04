import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/model/poi_category.dart';
import 'package:flutter_test_project/features/poi/model/poi_type.dart';
import 'package:flutter_test_project/shared/widgets/content_padding.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/filter_chip_bar.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../poi/ui/extensions/poi_category_ui.dart';
import '../../../poi/ui/extensions/poi_type_ui.dart';
import '../../model/poi_with_status_filter.dart';
import '../../model/sun_exposure_filter.dart';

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
          _buildSunExposure(l10n),
          _buildSwitch(
            title: l10n.filterFavouritesOnly,
            value: filter.favouritesOnly,
            onChanged: (value) =>
                onFilterChanged(filter.copyWith(favouritesOnly: value)),
          ),
          for (final category in POICategory.values) ...[
            _buildCategoryHeader(context, l10n, category),
            _buildTypeChips(l10n, category.types),
            if (category == POICategory.foodVenues)
              _buildSwitch(
                title: l10n.filterOutdoorSeating,
                value: filter.outdoorSeatingOnly,
                onChanged: (value) =>
                    onFilterChanged(filter.copyWith(outdoorSeatingOnly: value)),
              ),
          ],
        ],
      ),
    );
  }

  void _toggleCategory(POICategory category) {
    final selected = filter.poiTypes.toSet();
    final allSelected = category.types.every(selected.contains);

    if (allSelected) {
      selected.removeAll(category.types);
    } else {
      selected.addAll(category.types);
    }

    onFilterChanged(filter.copyWith(poiTypes: selected.toList()));
  }

  Widget _buildCategoryHeader(
    BuildContext context,
    AppLocalizations l10n,
    POICategory category,
  ) {
    return InkWell(
      onTap: () => _toggleCategory(category),
      borderRadius: BorderRadius.circular(8),
      child: Row(
        children: [
          Expanded(child: SectionHeader(title: category.displayName(l10n))),
        ],
      ),
    );
  }

  Widget _buildSwitch({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(title),
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _buildTypeChips(AppLocalizations l10n, List<POIType> types) {
    return FilterChipBar<POIType>(
      wrap: true,
      options: [
        for (final type in types)
          FilterChipOption(
            value: type,
            label: type.displayName(l10n),
            avatar: Image.asset(type.icon.iconAssetPath, width: 18, height: 18),
          ),
      ],
      selected: filter.poiTypes.toSet(),
      onToggled: (type) {
        final updatedTypes = List<POIType>.from(filter.poiTypes);
        if (!updatedTypes.remove(type)) {
          updatedTypes.add(type);
        }
        onFilterChanged(filter.copyWith(poiTypes: updatedTypes));
      },
    );
  }

  Widget _buildSunExposure(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<SunExposureFilter>(
            segments: <ButtonSegment<SunExposureFilter>>[
              ButtonSegment(
                value: SunExposureFilter.inTheSun,
                label: Text(l10n.filterSun),
                icon: Icon(Icons.wb_sunny_outlined, size: 18),
              ),
              ButtonSegment(
                value: SunExposureFilter.wherever,
                label: Text(l10n.filterBoth),
              ),
              ButtonSegment(
                value: SunExposureFilter.inTheShade,
                label: Text(l10n.filterShade),
                icon: Icon(Icons.cloud_queue, size: 18),
              ),
            ],
            selected: {filter.sunExposureFilter},
            onSelectionChanged: (newSelection) => onFilterChanged(
              filter.copyWith(sunExposureFilter: newSelection.first),
            ),
          ),
        ),
      ],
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
            sunExposureFilter: SunExposureFilter.wherever,
          ),
        ),
      ),
    );
  }
}
