import 'package:flutter/material.dart';

class BottomPanel extends StatelessWidget {
  const BottomPanel({
    super.key,
    required this.child,
    this.contentKey,
    this.onClose,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 20),
  });

  final Widget? child;

  final Object? contentKey;

  final VoidCallback? onClose;

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final child = this.child;

    return Align(
      alignment: Alignment.bottomCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => SlideTransition(
          position: Tween(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
        child: child == null
            ? const SizedBox.shrink(key: ValueKey('empty'))
            : Material(
                key: ValueKey(contentKey),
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
                        child: Padding(
                          padding: padding,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [const _Handle(), child],
                          ),
                        ),
                      ),
                      if (onClose != null)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: onClose,
                          ),
                        ),
                    ],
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
