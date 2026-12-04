import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/model/poi.dart';
import 'package:flutter_test_project/shared/extensions/time_of_day_formatting.dart';

import '../../../../shared/widgets/custom_icon_button.dart';
import '../../../../shared/widgets/time_picker.dart';
import '../../../../types/lat_lon.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../../../poi_with_status/model/poi_with_status_filter.dart';
import '../../../poi_with_status/ui/widgets/poi_filter_panel.dart';
import '../../../../shared/widgets/map/map_filter_wrapper.dart';
import 'sun_map_search_panel.dart';

enum FilterControlType { search, filter, timePicker }

class SunMapFilterControls extends StatelessWidget {
  const SunMapFilterControls({
    super.key,
    required this.activeControl,
    required this.onControlChanged,
    required this.currentTime,
    required this.selectedTime,
    required this.onTimeChanged,
    required this.filter,
    required this.onFilterChanged,
    required this.getSearchBias,
    required this.onSearchResultSelected,
    required this.onPoiSelected,
    required this.loadFavourites,
  });

  final FilterControlType? activeControl;
  final ValueChanged<FilterControlType?> onControlChanged;
  final TimeOfDay currentTime;
  final TimeOfDay selectedTime;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final PoiWithStatusFilter filter;
  final ValueChanged<PoiWithStatusFilter> onFilterChanged;
  final LatLon? Function() getSearchBias;
  final ValueChanged<LatLon> onSearchResultSelected;
  final ValueChanged<POI> onPoiSelected;
  final Future<List<PoiWithStatus>> Function() loadFavourites;

  void _onFilterControlPressed(FilterControlType control) {
    onControlChanged(activeControl == control ? null : control);
  }

  Widget? _buildPanel() {
    return switch (activeControl) {
      FilterControlType.search => SunMapSearchPanel(
        loadFavourites: loadFavourites,
        getBias: getSearchBias,
        onResultSelected: (result) {
          onSearchResultSelected(result.position);
          onControlChanged(null);
        },
        onPoiSelected: (item) {
          onPoiSelected(item);
          onControlChanged(null);
        },
      ),
      FilterControlType.filter => PoiFilterPanel(
        filter: filter,
        onFilterChanged: onFilterChanged,
      ),
      FilterControlType.timePicker => TimePicker(
        time: selectedTime,
        onChanged: onTimeChanged,
        now: currentTime,
      ),
      null => null,
    };
  }

  double _maxHeightFractionFor(FilterControlType control) => switch (control) {
    FilterControlType.search => 0.4,
    FilterControlType.filter => 1.0,
    FilterControlType.timePicker => 0.4,
  };

  Widget _buildButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Badge(
          isLabelVisible: filter.hasActiveFilters,
          smallSize: 10,
          child: CustomIconButton(
            icon: Icons.filter_list,
            onPressed: () => _onFilterControlPressed(FilterControlType.filter),
          ),
        ),
        CustomIconButton(
          icon: Icons.search,
          onPressed: () => _onFilterControlPressed(FilterControlType.search),
        ),
        CustomIconButton(
          icon: Icons.access_time,
          label: selectedTime.formatted,
          isPrimary: true,
          onPressed: () =>
              _onFilterControlPressed(FilterControlType.timePicker),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final control = activeControl;
    final panel = _buildPanel();

    if (control == null || panel == null) return _buildButtons();

    return SizedBox(
      width: double.infinity,
      child: MapFilterWrapper(
        maxHeightFraction: _maxHeightFractionFor(control),
        onFilterClose: () => onControlChanged(null),
        child: panel,
      ),
    );
  }
}
