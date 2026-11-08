import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../shared/widgets/custom_icon_button.dart';

class MapNavigationControls extends StatelessWidget {
  const MapNavigationControls({super.key, required this.controller});

  final MapLibreMapController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomIconButton(
          icon: Icons.add,
          onPressed: () => controller.animateCamera(CameraUpdate.zoomIn()),
        ),
        const SizedBox(height: 1),
        CustomIconButton(
          icon: Icons.remove,
          onPressed: () => controller.animateCamera(CameraUpdate.zoomOut()),
        ),
        const SizedBox(height: 8),
        CustomIconButton(
          icon: Icons.explore,
          onPressed: () => controller.animateCamera(CameraUpdate.bearingTo(0)),
        ),
      ],
    );
  }
}