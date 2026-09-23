import 'package:flutter/material.dart';

import '../../../shared/widgets/custom_icon_button.dart';

class MapFilterControls extends StatelessWidget {
  const MapFilterControls({
    super.key,
    required this.onSearchPressed,
    required this.onFilterPressed,
    required this.onTimePressed,
  });

  final VoidCallback onSearchPressed;
  final VoidCallback onFilterPressed;
  final VoidCallback onTimePressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomIconButton(icon: Icons.search, onPressed: onSearchPressed),
        const SizedBox(height: 8),
        CustomIconButton(icon: Icons.filter_list, onPressed: onFilterPressed),
        const SizedBox(height: 8),
        CustomIconButton(icon: Icons.access_time, onPressed: onTimePressed),
      ],
    );
  }
}