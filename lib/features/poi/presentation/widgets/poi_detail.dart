import 'package:flutter/material.dart';

import '../../../../shared/widgets/favourite_button.dart';

class PoiDetail extends StatelessWidget {
  const PoiDetail({
    super.key,
    required this.name,
    required this.attributes,
    required this.isFavourite,
    required this.onFavouritePressed,
    this.website,
  });

  final String name;
  final List<Widget> attributes;
  final bool isFavourite;
  final VoidCallback onFavouritePressed;
  final String? website;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTitleWithFavourite(theme),
        const SizedBox(height: 12),
        ...attributes,
        if (website != null) ...[
          const SizedBox(height: 16),
          InkWell(
            onTap: () {
              debugPrint("website clicked");
            },
            child: Row(
              children: [
                Icon(
                  Icons.language,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    website!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      decoration: TextDecoration.underline,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Row _buildTitleWithFavourite(ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            name,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        FavoriteButton(
          isFavourite: isFavourite,
          onPressed: onFavouritePressed,
        ),
      ],
    );
  }
}