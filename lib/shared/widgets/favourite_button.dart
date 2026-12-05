import 'package:flutter/material.dart';
import 'package:flutter_test_project/core/theme/feature_colors.dart';

class FavoriteIcon extends StatelessWidget {
  const FavoriteIcon({super.key, required this.isFavourite, this.onPressed});

  final bool isFavourite;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        isFavourite ? Icons.favorite : Icons.favorite_border,
        color: isFavourite
            ? FeatureColors.standard.favourite
            : theme.iconTheme.color,
      ),
    );
  }
}
