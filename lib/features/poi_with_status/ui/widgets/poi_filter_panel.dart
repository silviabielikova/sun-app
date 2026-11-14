import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/model/poi_category.dart';
import 'package:flutter_test_project/features/poi/model/poi_type.dart';

import '../../../../shared/widgets/section_header.dart';
import '../../../poi/ui/extensions/poi_type_ui.dart';
import '../../../poi/ui/poi_type_visual.dart';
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildResetButton(),
          const SizedBox(height: 10),
          _buildSunExposure(context),
          _buildFavouritesSwitch(),
          for (final category in POICategory.values) ...[
            SectionHeader(title: category.displayName),
            _buildTypeChips(category.types),
            if (category == POICategory.foodVenues)
              SwitchListTile(
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text('With outdoor seating'),
                value: filter.outdoorSeatingOnly,
                onChanged: (value) =>
                    onFilterChanged(filter.copyWith(outdoorSeatingOnly: value)),
              ),
          ],
        ],
      ),
    );
  }

  SwitchListTile _buildFavouritesSwitch() {
    return SwitchListTile(
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
          title: const Text('My favourites only'),
          value: filter.favouritesOnly,
          onChanged: (value) =>
              onFilterChanged(filter.copyWith(favouritesOnly: value)),
        );
  }

  Widget _buildTypeChips(List<POIType> types) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final type in types)
          FilterChip(
            label: Text(type.displayName),
            avatar: Image.asset(
              POITypeIcons[type]?.iconAssetPath ??
                  POITypeIcons[POIType.unknown]!.iconAssetPath,
              width: 18,
              height: 18,
            ),
            selected: filter.poiTypes.contains(type),
            onSelected: (selected) {
              final updatedTypes = List<POIType>.from(filter.poiTypes);
              if (selected) {
                updatedTypes.add(type);
              } else {
                updatedTypes.remove(type);
              }
              onFilterChanged(filter.copyWith(poiTypes: updatedTypes));
            },
          ),
      ],
    );
  }

  Widget _buildSunExposure(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<SunExposureFilter>(
            segments: const <ButtonSegment<SunExposureFilter>>[
              ButtonSegment(
                value: SunExposureFilter.inTheSun,
                label: Text('Sun'),
                icon: Icon(Icons.wb_sunny_outlined, size: 18),
              ),
              ButtonSegment(
                value: SunExposureFilter.wherever,
                label: Text('Both'),
              ),
              ButtonSegment(
                value: SunExposureFilter.inTheShade,
                label: Text('Shade'),
                icon: Icon(Icons.cloud_queue, size: 18),
              ),
            ],
            selected: {filter.sunExposureFilter},
            onSelectionChanged: (newSelection) =>
                onFilterChanged(
                  filter.copyWith(sunExposureFilter: newSelection.first),
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildResetButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
          icon: const Icon(Icons.restart_alt, size: 18),
          label: const Text('Reset all filters'),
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
    ),)
    ,
    )
    ,
    );
  }
}
