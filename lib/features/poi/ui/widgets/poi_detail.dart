import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/model/poi_type.dart';

import '../../../../shared/widgets/favourite_button.dart';
import '../poi_type_ui.dart';

class PoiDetail extends StatelessWidget {
  const PoiDetail({
    super.key,
    this.name,
    required this.type,
    required this.attributes,
    required this.isFavourite,
    required this.onFavouritePressed,
    this.website,
  });

  static const double _bodyHorizontalPadding = 20;
  static const double _titleHorizontalPadding = 0;

  final String? name;
  final POIType type;
  final List<Widget> attributes;
  final bool isFavourite;
  final VoidCallback onFavouritePressed;
  final String? website;

  String get _title {
    return name == null ? type.displayName : name!;
  }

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
              Text(type.displayName),
              ...attributes,
              if (website != null) ...[
                const SizedBox(height: 16),
                _buildWebsite(theme),
              ],
            ],
          ),
        ),
      ],
    );
  }

  InkWell _buildWebsite(ThemeData theme) {
    return InkWell(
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
            _title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
