import 'package:flutter/material.dart';

import '../../../shared/widgets/custom_icon_button.dart';
import '../types/filter_control_types.dart';

class MapFilterControls extends StatelessWidget {
  const MapFilterControls({super.key, required this.onFilterControlPressed});

  final void Function(FilterControlType filterType) onFilterControlPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomIconButton(
          icon: Icons.search,
          onPressed: () => onFilterControlPressed(FilterControlType.search),
        ),
        const SizedBox(height: 8),
        CustomIconButton(
          icon: Icons.filter_list,
          onPressed: () => onFilterControlPressed(FilterControlType.filter),
        ),
        const SizedBox(height: 8),
        CustomIconButton(
          icon: Icons.access_time,
          onPressed: () => onFilterControlPressed(FilterControlType.timePicker),
        ),
      ],
    );
  }
}
