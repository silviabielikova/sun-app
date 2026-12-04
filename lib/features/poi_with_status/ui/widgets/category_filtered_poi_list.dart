import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi_with_status/ui/widgets/poi_list.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/filter_chip_bar.dart';
import '../../../../shared/widgets/loading_future_builder.dart';
import '../../../poi/model/poi_category.dart';
import '../../../poi/ui/extensions/poi_category_ui.dart';
import '../../model/poi_with_status.dart';

class CategoryFilteredPoiList extends StatefulWidget {
  const CategoryFilteredPoiList({
    super.key,
    required this.poisFuture,
    required this.onPoiSelected,
  });

  final Future<List<PoiWithStatus>> poisFuture;
  final ValueChanged<PoiWithStatus> onPoiSelected;

  @override
  State<CategoryFilteredPoiList> createState() =>
      _CategoryFilteredPoiListState();
}

class _CategoryFilteredPoiListState extends State<CategoryFilteredPoiList> {
  final Set<POICategory> _selectedCategories = {};

  void _toggleCategory(POICategory category) {
    setState(() {
      if (!_selectedCategories.remove(category)) {
        _selectedCategories.add(category);
      }
    });
  }

  List<PoiWithStatus> _applyFilter(List<PoiWithStatus> pois) =>
      _selectedCategories.isEmpty
      ? pois
      : pois
            .where((p) => _selectedCategories.contains(p.poi.type.category))
            .toList();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LoadingFutureBuilder<List<PoiWithStatus>>(
      future: widget.poisFuture,
      builder: (context, pois) {
        if (pois.isEmpty) {
          return _buildMessage(l10n.favouritesEmpty);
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
                selected: _selectedCategories,
                onToggled: _toggleCategory,
                center: true,
              ),
            ),
            Flexible(
              child: filtered.isEmpty
                  ? _buildMessage(l10n.favouritesEmptyCategory)
                  : PoiList(pois: filtered, onPoiTap: widget.onPoiSelected),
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
