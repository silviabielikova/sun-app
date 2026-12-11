import 'package:flutter/material.dart';

class CustomIconButton extends StatelessWidget {
  const CustomIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
    this.isPrimary = false,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? label;

  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final background = isPrimary ? scheme.primary : scheme.surfaceContainerLowest;
    final foreground = isPrimary ? scheme.onPrimary : scheme.onSurface;

    final ShapeBorder shape = label == null
        ? const CircleBorder()
        : const StadiumBorder();

    return Material(
      color: background,
      surfaceTintColor: isPrimary ? Colors.transparent : scheme.surfaceTint,
      shadowColor: scheme.shadow,
      elevation: 6,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        customBorder: shape,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: label == null ? 0 : 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: foreground),
                if (label != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: foreground,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
