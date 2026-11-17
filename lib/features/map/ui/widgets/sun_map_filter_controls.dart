import 'package:flutter/material.dart';
import 'package:flutter_test_project/shared/extensions/time_of_day_formatting.dart';

import '../../../../shared/widgets/custom_icon_button.dart';
import '../../../../shared/widgets/time_picker.dart';
import '../../../../types/lat_lon.dart';
import '../../../geo_search/model/search_result.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../../../poi_with_status/model/poi_with_status_filter.dart';
import '../../../poi_with_status/ui/widgets/poi_filter_panel.dart';
import '../../../../shared/widgets/map/map_filter_wrapper.dart';
import 'sun_map_search_panel.dart';

enum FilterControlType { search, filter, timePicker }

class SunMapFilterControls extends StatefulWidget {
  const SunMapFilterControls({
    super.key,
    required this.selectedTime,
    required this.onTimeChanged,
    required this.filter,
    required this.onFilterChanged,
    required this.onSearchResultSelected,
    required this.getSearchBias,
    required this.onFavouriteSelected,
    required this.loadFavourites,
  });

  final TimeOfDay selectedTime;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final PoiWithStatusFilter filter;
  final ValueChanged<PoiWithStatusFilter> onFilterChanged;
  final ValueChanged<SearchResult> onSearchResultSelected;
  final LatLon? Function() getSearchBias;
  final ValueChanged<PoiWithStatus> onFavouriteSelected;
  final Future<List<PoiWithStatus>> Function() loadFavourites;

  @override
  State<SunMapFilterControls> createState() => _SunMapFilterControlsState();
}

class _SunMapFilterControlsState extends State<SunMapFilterControls> {
  FilterControlType? _chosenFilterControl;

  void _onFilterControlChanged(FilterControlType? control) {
    setState(() => _chosenFilterControl = control);
  }

  void _onFilterControlPressed(FilterControlType control) {
    _onFilterControlChanged(_chosenFilterControl == control ? null : control);
  }

  Widget? _buildPanel() {
    return switch (_chosenFilterControl) {
      FilterControlType.search => SunMapSearchPanel(
        loadFavourites: widget.loadFavourites,
        getBias: widget.getSearchBias,
        onResultSelected: (result) {
          widget.onSearchResultSelected(result);
          _onFilterControlChanged(null);
        },
        onFavouriteSelected: (item) {
          widget.onFavouriteSelected(item);
          _onFilterControlChanged(null);
        },
      ),
      FilterControlType.filter => PoiFilterPanel(
        filter: widget.filter,
        onFilterChanged: widget.onFilterChanged,
      ),
      FilterControlType.timePicker => TimePicker(
        time: widget.selectedTime,
        onChanged: widget.onTimeChanged,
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
      children: [
        Badge(
          isLabelVisible: widget.filter.hasActiveFilters,
          smallSize: 10,
          child: CustomIconButton(
            icon: Icons.filter_list,
            onPressed: () => _onFilterControlPressed(FilterControlType.filter),
          ),
        ),
        const SizedBox(height: 8),
        CustomIconButton(
          icon: Icons.access_time,
          label: widget.selectedTime.formatted,
          onPressed: () =>
              _onFilterControlPressed(FilterControlType.timePicker),
        ),
        const SizedBox(height: 8),
        CustomIconButton(
          icon: Icons.search,
          onPressed: () => _onFilterControlPressed(FilterControlType.search),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final control = _chosenFilterControl;
    final panel = _buildPanel();

    if (control == null || panel == null) return _buildButtons();

    return SizedBox(
      width: double.infinity,
      child: MapFilterWrapper(
        maxHeightFraction: _maxHeightFractionFor(control),
        closeButtonPosition: control == FilterControlType.filter
            ? CloseButtonPosition.top
            : CloseButtonPosition.trailing,
        onFilterClose: () => _onFilterControlChanged(null),
        child: panel,
      ),
    );
  }
}
