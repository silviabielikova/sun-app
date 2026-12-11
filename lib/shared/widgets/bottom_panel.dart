import 'package:flutter/material.dart';

import 'custom_close_button.dart';

class BottomPanel extends StatelessWidget {
  const BottomPanel({
    super.key,
    required this.child,
    this.contentKey,
    this.onClose,
    this.maxHeightFactor = 0.5,
    this.padding = const EdgeInsets.fromLTRB(0, 8, 0, 0),
  });

  final Widget? child;
  final Object? contentKey;
  final VoidCallback? onClose;
  final double maxHeightFactor;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final child = this.child;
    final maxHeight = MediaQuery.sizeOf(context).height * maxHeightFactor;

    return Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: Alignment.bottomCenter,
            children: [...previousChildren, ?currentChild],
          );
        },
        transitionBuilder: (child, animation) => SlideTransition(
          position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
        child: child == null
            ? const SizedBox.shrink(key: ValueKey('empty'))
            : Dismissible(
                key: ValueKey(contentKey),
                direction: onClose != null
                    ? DismissDirection.down
                    : DismissDirection.none,
                onDismissed: (_) => onClose?.call(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  child: Material(
                    elevation: 8,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SizedBox(
                      width: double.infinity,
                      child: Stack(
                        children: [
                          SafeArea(
                            top: false,
                            minimum: const EdgeInsets.only(bottom: 12),
                            child: Padding(
                              padding: padding,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const _Handle(),
                                  Flexible(child: child),
                                ],
                              ),
                            ),
                          ),
                          if (onClose != null)
                            Positioned(
                              top: 4,
                              right: 4,
                              child: CustomCloseButton(onPressed: onClose!),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Theme.of(context).dividerColor,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
