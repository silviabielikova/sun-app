import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/map/widgets/sun_map.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../shared/widgets/time_picker.dart';
import 'map_filter_controls.dart';
import 'map_navigation_controls.dart';

class MapControlsOverlay extends StatelessWidget {
  final MapLibreMapController controller;
  final FilterControlType? chosenFilterControl;
  final TimeOfDay selectedTime;
  final VoidCallback onSearchPressed;
  final VoidCallback onFilterPressed;
  final VoidCallback onTimePressed;
  final ValueChanged<TimeOfDay> onTimeChanged;

  const MapControlsOverlay({
    super.key,
    required this.controller,
    required this.chosenFilterControl,
    required this.selectedTime,
    required this.onSearchPressed,
    required this.onFilterPressed,
    required this.onTimePressed,
    required this.onTimeChanged,
  });

  bool get _isTimePickerVisible =>
      chosenFilterControl == FilterControlType.timePicker;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (!_isTimePickerVisible) ...[
          Positioned(
            top: 48,
            right: 16,
            child: MapNavigationControls(controller: controller),
          ),
          Positioned(
            top: 48,
            left: 16,
            child: MapFilterControls(
              onSearchPressed: onSearchPressed,
              onFilterPressed: onFilterPressed,
              onTimePressed: onTimePressed,
            ),
          ),
        ],
        if (_isTimePickerVisible)
          Positioned(
            top: 48,
            left: 16,
            right: 16,
            child: TimePicker(
              time: TimeOfDay(hour: selectedTime.hour, minute: selectedTime.minute),
              onChanged: onTimeChanged,
            ),
          ),
      ],
    );
  }
}