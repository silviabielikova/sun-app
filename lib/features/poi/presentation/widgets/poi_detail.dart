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

  static const double _bodyHorizontalPadding = 20;
  static const double _titleHorizontalPadding = 0;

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
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _titleHorizontalPadding,
          ),
          child: _buildTitleWithFavourite(theme),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _bodyHorizontalPadding,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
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
          ),
        ),
      ],
    );
  }

  Row _buildTitleWithFavourite(ThemeData theme) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FavoriteButton(isFavourite: isFavourite, onPressed: onFavouritePressed),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            name,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
