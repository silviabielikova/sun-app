import 'package:flutter/material.dart';

import '../../../../shared/widgets/custom_bottom_sheet.dart';
import '../../../../shared/widgets/favourite_button.dart';

class PoiDetail extends StatelessWidget {
  const PoiDetail({
    super.key,
    required this.name,
    required this.attributes,
    this.website,
  });

  final String name;
  final List<Widget> attributes;
  final String? website;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CustomBottomSheet(
      child: Column(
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
                  Icon(Icons.language, size: 18, color: theme.colorScheme.primary),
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
        const FavoriteButton(),
      ],
    );
  }
}