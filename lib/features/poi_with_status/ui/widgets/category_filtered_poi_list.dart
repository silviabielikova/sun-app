import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi_with_status/ui/widgets/poi_list.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/filter_chip_bar.dart';
import '../../../../shared/widgets/loading_future_builder.dart';
import '../../../poi/model/poi_category.dart';
import '../../../poi/ui/extensions/poi_category_ui.dart';
import '../../model/poi_with_status.dart';

class CategoryFilteredPoiList extends StatelessWidget {
  const CategoryFilteredPoiList({
    super.key,
    required this.poisFuture,
    required this.selectedCategories,
    required this.onCategoryToggled,
    required this.onPoiSelected,
    required this.emptyMessage,
    required this.emptyFilteredMessage,
  });

  final Future<List<PoiWithStatus>> poisFuture;
  final Set<POICategory> selectedCategories;
  final ValueChanged<POICategory> onCategoryToggled;
  final ValueChanged<PoiWithStatus> onPoiSelected;
  final String emptyMessage;
  final String emptyFilteredMessage;

  List<PoiWithStatus> _applyFilter(List<PoiWithStatus> pois) =>
      selectedCategories.isEmpty
      ? pois
      : pois
            .where((p) => selectedCategories.contains(p.poi.type.category))
            .toList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LoadingFutureBuilder<List<PoiWithStatus>>(
      future: poisFuture,
      builder: (context, pois) {
        if (pois.isEmpty) {
          return _buildMessage(emptyMessage);
        }

        final filtered = _applyFilter(pois);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: FilterChipBar<POICategory>(
                options: [
                  for (final c in POICategory.values)
                    FilterChipOption(value: c, label: c.displayName(l10n)),
                ],
                selected: selectedCategories,
                onToggled: onCategoryToggled,
                center: true,
              ),
            ),
            Flexible(
              child: filtered.isEmpty
                  ? _buildMessage(emptyFilteredMessage)
                  : PoiList(pois: filtered, onPoiTap: onPoiSelected),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMessage(String text) => Padding(
    padding: const EdgeInsets.all(16),
    child: Center(child: Text(text, textAlign: TextAlign.center)),
  );
}
