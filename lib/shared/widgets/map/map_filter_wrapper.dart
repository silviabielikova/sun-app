import 'package:flutter/material.dart';

import '../custom_close_button.dart';

class MapFilterWrapper extends StatelessWidget {
  const MapFilterWrapper({
    super.key,
    required this.child,
    required this.onFilterClose,
    this.maxHeightFraction = 1.0,
  });

  final Widget child;
  final VoidCallback onFilterClose;
  final double maxHeightFraction;

  static const double _closeButtonOverhang = 12;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: constraints.maxHeight * maxHeightFraction,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  _closeButtonOverhang,
                  _closeButtonOverhang,
                  _closeButtonOverhang,
                  0,
                ),
                child: Material(
                  elevation: 2,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: child,
                ),
              ),
              Positioned(
                top: 0,
                right: 0,
                child: Material(
                  elevation: 3,
                  shape: const CircleBorder(),
                  color: Theme.of(context).colorScheme.surface,
                  clipBehavior: Clip.antiAlias,
                  child: CustomCloseButton(
                    compact: true,
                    onPressed: onFilterClose,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
