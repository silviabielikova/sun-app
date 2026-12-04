import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/favourite_button.dart';
import '../../model/poi.dart';
import '../extensions/poi_ui.dart';

class PoiDetailHeader extends StatelessWidget {
  const PoiDetailHeader({
    super.key,
    required this.poi,
    required this.isFavourite,
    required this.onFavouritePressed,
  });

  final POI poi;
  final bool isFavourite;
  final VoidCallback onFavouritePressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FavoriteIcon(isFavourite: isFavourite, onPressed: onFavouritePressed),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            poi.displayName(l10n),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
