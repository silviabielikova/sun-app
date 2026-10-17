import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/weather/model/weather_forecast.dart';
import 'package:flutter_test_project/features/weather/ui/weather_info.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../shared/widgets/time_picker.dart';
import '../types/filter_control_types.dart';
import 'map_filter_controls.dart';
import 'map_navigation_controls.dart';

class MapOverlay extends StatelessWidget {
  final MapLibreMapController controller;
  final FilterControlType? chosenFilterControl;
  final TimeOfDay selectedTime;
  final void Function(FilterControlType filterType) onFilterControlPressed;
  final ValueChanged<TimeOfDay> onTimeChanged;
  final WeatherForecast? weatherForecast;

  const MapOverlay({
    super.key,
    required this.controller,
    required this.chosenFilterControl,
    required this.selectedTime,
    required this.onFilterControlPressed,
    required this.onTimeChanged,
    required this.weatherForecast,
  });

  bool get _isTimePickerVisible =>
      chosenFilterControl == FilterControlType.timePicker;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (weatherForecast != null)
          Positioned(
            bottom: 16,
            left: 16,
            child: WeatherInfo(weather: weatherForecast!.at(selectedTime)),
          ),
        if (!_isTimePickerVisible) ...[
          Positioned(
            top: 48,
            right: 16,
            child: MapNavigationControls(controller: controller),
          ),
          Positioned(
            top: 48,
            left: 16,
            child: MapFilterControls(onFilterControlPressed: onFilterControlPressed),
          ),
        ],
        if (_isTimePickerVisible)
          Positioned(
            top: 48,
            left: 16,
            right: 16,
            child: TimePicker(
              time: selectedTime,
              onChanged: onTimeChanged,
            ),
          ),
      ],
    );
  }
}