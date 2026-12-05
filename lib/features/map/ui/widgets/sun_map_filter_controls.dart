import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/model/poi.dart';
import 'package:flutter_test_project/features/poi_with_status/ui/widgets/category_filtered_poi_list.dart';
import 'package:flutter_test_project/shared/extensions/time_of_day_formatting.dart';

import '../../../../core/theme/feature_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/custom_icon_button.dart';
import '../../../../shared/widgets/pinned_header_panel.dart';
import '../../../../shared/widgets/time_picker.dart';
import '../../../../types/lat_lon.dart';
import '../../../poi_with_status/model/poi_with_status.dart';
import '../../../poi_with_status/model/poi_with_status_filter.dart';
import '../../../poi_with_status/ui/widgets/poi_filter_panel.dart';
import '../../../../shared/widgets/map/closable_panel.dart';
import 'sun_map_search_panel.dart';

enum FilterControlType { search, filter, timePicker, favourites }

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

  Widget? _buildPanel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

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
      FilterControlType.timePicker => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 0),
        child: TimePicker(
          time: selectedTime,
          onChanged: onTimeChanged,
          now: currentTime,
        ),
      ),
      FilterControlType.favourites => PinnedHeaderPanel.scrollable(
        header: Text(
          l10n.favouritePlacesTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        child: CategoryFilteredPoiList(
          poisFuture: loadFavourites(),
          onPoiSelected: (item) {
            onPoiSelected(item.poi);
            onControlChanged(null);
          },
        ),
      ),
      null => null,
    };
  }

  double _maxHeightFractionFor(FilterControlType control) => switch (control) {
    FilterControlType.search => 0.4,
    FilterControlType.filter => 1.0,
    FilterControlType.timePicker => 0.4,
    FilterControlType.favourites => 0.4,
  };

  Widget _buildButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Badge(
          isLabelVisible: filter.hasActiveFilters,
          backgroundColor: FeatureColors.standard.favourite,
          smallSize: 10,
          child: CustomIconButton(
            icon: Icons.filter_list,
            onPressed: () => _onFilterControlPressed(FilterControlType.filter),
          ),
        ),
        CustomIconButton(
          icon: Icons.favorite_border,
          onPressed: () =>
              _onFilterControlPressed(FilterControlType.favourites),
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
    final panel = _buildPanel(context);

    if (control == null || panel == null) return _buildButtons();

    return SizedBox(
      width: double.infinity,
      child: ClosablePanel(
        maxHeightFraction: _maxHeightFractionFor(control),
        onClose: () => onControlChanged(null),
        child: panel,
      ),
    );
  }
}
