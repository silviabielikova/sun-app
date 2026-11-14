import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi_with_status/ui/widgets/poi_list.dart';
import 'package:flutter_test_project/shared/extensions/time_of_day_formatting.dart';

import '../../../../shared/widgets/custom_icon_button.dart';
import '../../../../shared/widgets/time_picker.dart';
import '../../../../types/lat_lon.dart';
import '../../../geo_search/model/search_result.dart';
import '../../../geo_search/ui/geo_search_bar.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../../../poi_with_status/model/poi_with_status_filter.dart';
import '../../../poi_with_status/ui/widgets/poi_filter_panel.dart';
import '../../types/filter_control_types.dart';
import 'map_filter_wrapper.dart';

class MapFilterControls extends StatefulWidget {
  const MapFilterControls({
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
  State<MapFilterControls> createState() => _MapFilterControlsState();
}

class _MapFilterControlsState extends State<MapFilterControls> {
  FilterControlType? _chosenFilterControl;
  Future<List<PoiWithStatus>>? _favourites;

  void _onFilterControlChanged(FilterControlType? control) {
    setState(() {
      _chosenFilterControl = control;
      if (control == FilterControlType.search) {
        _favourites = widget.loadFavourites();
      }
    });
  }

  void _onFilterControlPressed(FilterControlType control) {
    _onFilterControlChanged(_chosenFilterControl == control ? null : control);
  }

  Widget? _buildPanel() {
    return switch (_chosenFilterControl) {
      FilterControlType.search => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GeoSearchBar(
            getBias: widget.getSearchBias,
            onResultSelected: (r) {
              widget.onSearchResultSelected(r);
              _onFilterControlChanged(null);
            },
          ),
          Flexible(
            child: FutureBuilder<List<PoiWithStatus>>(
              future: _favourites,
              builder: (context, snapshot) {
                final favourites = snapshot.data ?? const <PoiWithStatus>[];
                if (favourites.isEmpty) return const SizedBox.shrink();
                return PoiList(
                  pois: favourites,
                  onPoiTap: (item) {
                    widget.onFavouriteSelected(item);
                    _onFilterControlChanged(null);
                  },
                );
              },
            ),
          ),
        ],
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
    final panel = _buildPanel();

    if (panel == null) return _buildButtons();

    final isFilter = _chosenFilterControl == FilterControlType.filter;

    return SizedBox(
      width: double.infinity,
      child: MapFilterWrapper(
        maxHeightFraction: 1,
        closeButtonPosition: isFilter
            ? CloseButtonPosition.top
            : CloseButtonPosition.trailing,
        onFilterClose: () => _onFilterControlChanged(null),
        child: panel,
      ),
    );
  }
}
