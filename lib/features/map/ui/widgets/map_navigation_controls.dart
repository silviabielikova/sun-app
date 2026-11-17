import 'package:flutter/material.dart';

import '../../../../shared/widgets/custom_icon_button.dart';

class MapNavigationControls extends StatelessWidget {
  const MapNavigationControls({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetNorth,
    required this.onGoToMyLocation,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onResetNorth;

  final Future<bool> Function() onGoToMyLocation;

  Future<void> _goToMyLocation(BuildContext context) async {
    final ok = await onGoToMyLocation();
    if (ok || !context.mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Location unavailable')));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomIconButton(icon: Icons.add, onPressed: onZoomIn),
        const SizedBox(height: 8),
        CustomIconButton(icon: Icons.remove, onPressed: onZoomOut),
        const SizedBox(height: 8),
        CustomIconButton(icon: Icons.explore, onPressed: onResetNorth),
        const SizedBox(height: 8),
        CustomIconButton(
          icon: Icons.my_location,
          onPressed: () => _goToMyLocation(context),
        ),
      ],
    );
  }
}
