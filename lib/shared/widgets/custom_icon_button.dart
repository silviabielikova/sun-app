import 'package:flutter/material.dart';

class CustomIconButton extends StatelessWidget {
  const CustomIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.label,
  });

  final IconData icon;
  final VoidCallback onPressed;

  final String? label;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    final ShapeBorder shape = label == null
        ? const CircleBorder()
        : const StadiumBorder();

    return Material(
      color: Colors.white,
      elevation: 2,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        customBorder: shape,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: label == null ? 0 : 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20),
                if (label != null) ...[const SizedBox(width: 6), Text(label)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
