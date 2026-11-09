import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../../../../shared/widgets/custom_icon_button.dart';

class MapNavigationControls extends StatelessWidget {
  const MapNavigationControls({super.key, required this.controller});

  final MapLibreMapController controller;

  Future<void> _goToMyLocation(BuildContext context) async {
    final position = await controller.requestMyLocationLatLng();
    if (position == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location unavailable')),
      );
      return;
    }
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(position, 17.5),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomIconButton(
          icon: Icons.add,
          onPressed: () => controller.animateCamera(CameraUpdate.zoomIn()),
        ),
        const SizedBox(height: 8),
        CustomIconButton(
          icon: Icons.remove,
          onPressed: () => controller.animateCamera(CameraUpdate.zoomOut()),
        ),
        const SizedBox(height: 8),
        CustomIconButton(
          icon: Icons.explore,
          onPressed: () => controller.animateCamera(CameraUpdate.bearingTo(0)),
        ),
        const SizedBox(height: 8),
        CustomIconButton(
          icon: Icons.my_location,
          onPressed: () => _goToMyLocation(context),
        ),
      ],
    );
  }
}