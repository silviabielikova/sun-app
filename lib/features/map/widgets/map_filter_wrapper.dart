import 'package:flutter/material.dart';

enum CloseButtonPosition { top, trailing }

class MapFilterWrapper extends StatefulWidget {
  const MapFilterWrapper({
    super.key,
    required this.child,
    required this.onFilterClose,
    this.maxHeightFraction = 1.0,
    this.closeButtonPosition = CloseButtonPosition.top,
  });

  final Widget child;
  final VoidCallback onFilterClose;
  final double maxHeightFraction;
  final CloseButtonPosition closeButtonPosition;

  @override
  State<MapFilterWrapper> createState() => _MapFilterWrapperState();
}

class _MapFilterWrapperState extends State<MapFilterWrapper> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final closeButton = IconButton(
      icon: const Icon(Icons.close),
      iconSize: 20,
      onPressed: widget.onFilterClose,
      padding: const EdgeInsets.all(6),
      constraints: const BoxConstraints(),
      visualDensity: VisualDensity.compact,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: constraints.maxHeight * widget.maxHeightFraction,
          ),
          child: Material(
            elevation: 2,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: switch (widget.closeButtonPosition) {
              CloseButtonPosition.top => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4, right: 4),
                      child: closeButton,
                    ),
                  ),
                  Flexible(
                    child: Scrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        child: widget.child,
                      ),
                    ),
                  ),
                ],
              ),
              CloseButtonPosition.trailing => Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: widget.child),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: closeButton,
                  ),
                ],
              ),
            },
          ),
        );
      },
    );
  }
}
