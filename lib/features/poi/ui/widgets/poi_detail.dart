import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/model/poi_type.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/favourite_button.dart';
import '../extensions/poi_type_ui.dart';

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

  String _title(AppLocalizations l10n) {
    return name ?? type.displayName(l10n);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _titleHorizontalPadding,
          ),
          child: _buildTitleWithFavourite(theme, l10n),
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

  Row _buildTitleWithFavourite(ThemeData theme, AppLocalizations l10n) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FavoriteIcon(isFavourite: isFavourite, onPressed: onFavouritePressed),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            _title(l10n),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
