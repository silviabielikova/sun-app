import 'package:flutter/material.dart' hide SearchBar;
import 'package:flutter_test_project/features/poiWithStatus/model/poi_with_status_filter.dart';
import 'package:flutter_test_project/shared/extensions/time_of_day_formatting.dart';

import '../../../../shared/widgets/custom_icon_button.dart';
import '../../../../shared/widgets/search_bar.dart';
import '../../../../shared/widgets/time_picker.dart';
import '../../../poiWithStatus/ui/widgets/poi_filter_panel.dart';
import '../../types/filter_control_types.dart';
import 'map_filter_wrapper.dart';

class MapFilterControls extends StatefulWidget {
  const MapFilterControls({
    super.key,
    required this.selectedTime,
    required this.onTimeChanged,
    required this.filter,
    required this.onFilterChanged,
  });

  final TimeOfDay selectedTime;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final PoiWithStatusFilter filter;
  final ValueChanged<PoiWithStatusFilter> onFilterChanged;

  @override
  State<MapFilterControls> createState() => _MapFilterControlsState();
}

class _MapFilterControlsState extends State<MapFilterControls> {
  FilterControlType? _chosenFilterControl;

  void _onFilterControlChanged(FilterControlType? control) {
    setState(() => _chosenFilterControl = control);
  }

  void _onFilterControlPressed(FilterControlType control) {
    _onFilterControlChanged(_chosenFilterControl == control ? null : control);
  }

  Widget? _buildPanel() {
    return switch (_chosenFilterControl) {
      FilterControlType.search => SearchBar(onChanged: (String value) {}),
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

  Widget _buildButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        const SizedBox(height: 8),
        Badge(
          isLabelVisible: widget.filter.hasActiveFilters,
          smallSize: 10,
          child: CustomIconButton(
            icon: Icons.filter_list,
            onPressed: () => _onFilterControlPressed(FilterControlType.filter),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final panel = _buildPanel();

    if (panel == null) return _buildButtons();

    final isFilter = _chosenFilterControl == FilterControlType.filter;

    return SizedBox(
      width: double.infinity,
      child: MapFilterWrapper(
        maxHeightFraction: 0.6,
        closeButtonPosition: isFilter
            ? CloseButtonPosition.top
            : CloseButtonPosition.trailing,
        onFilterClose: () => _onFilterControlChanged(null),
        child: panel,
      ),
    );
  }
}
