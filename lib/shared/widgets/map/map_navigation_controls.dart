import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../custom_icon_button.dart';

enum ResetLocationType { resetNorth, resetLocation }

class MapNavigationControls extends StatelessWidget {
  const MapNavigationControls({
    super.key,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onResetNorth,
    required this.onGoToMyLocation,
    required this.bearing,
  });

  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  final VoidCallback onResetNorth;
  final Future<bool> Function() onGoToMyLocation;

  final ValueListenable<double> bearing;

  static bool _isRotated(double bearing) {
    final b = bearing % 360;
    return b > 0.5 && b < 359.5;
  }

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
        ValueListenableBuilder<double>(
          valueListenable: bearing,
          builder: (context, value, _) {
            final rotated = _isRotated(value);
            return CustomIconButton(
              icon: rotated ? Icons.explore : Icons.my_location,
              onPressed: rotated
                  ? onResetNorth
                  : () => _goToMyLocation(context),
            );
          },
        ),
      ],
    );
  }
}
