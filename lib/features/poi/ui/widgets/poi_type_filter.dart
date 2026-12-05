import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../../../shared/widgets/filter_chip_bar.dart';
import '../../../../../shared/widgets/section_header.dart';
import '../../model/poi_category.dart';
import '../../model/poi_type.dart';
import '../extensions/poi_category_ui.dart';
import '../extensions/poi_type_ui.dart';

class PoiTypeFilter extends StatelessWidget {
  const PoiTypeFilter({
    super.key,
    required this.selectedTypes,
    required this.onTypesChanged,
    required this.outdoorSeatingOnly,
    required this.onOutdoorSeatingChanged,
  });

  static const double _headerRadius = 8;

  final List<POIType> selectedTypes;
  final ValueChanged<List<POIType>> onTypesChanged;
  final bool outdoorSeatingOnly;
  final ValueChanged<bool> onOutdoorSeatingChanged;

  void _toggleCategory(POICategory category) {
    final updated = selectedTypes.toSet();
    final allSelected = category.types.every(updated.contains);

    if (allSelected) {
      updated.removeAll(category.types);
    } else {
      updated.addAll(category.types);
    }

    onTypesChanged(updated.toList());
  }

  void _toggleType(POIType type) {
    final updated = List<POIType>.from(selectedTypes);
    if (!updated.remove(type)) {
      updated.add(type);
    }
    onTypesChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedSet = selectedTypes.toSet();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final category in POICategory.values) ...[
          _buildCategoryHeader(l10n, category),
          _buildTypeChips(l10n, category.types, selectedSet),
          if (category == POICategory.foodVenues)
            _buildOutdoorSeatingSwitch(l10n),
        ],
      ],
    );
  }

  Widget _buildCategoryHeader(AppLocalizations l10n, POICategory category) {
    return InkWell(
      onTap: () => _toggleCategory(category),
      borderRadius: BorderRadius.circular(_headerRadius),
      child: Row(
        children: [
          Expanded(child: SectionHeader(title: category.displayName(l10n))),
        ],
      ),
    );
  }

  Widget _buildTypeChips(
    AppLocalizations l10n,
    List<POIType> types,
    Set<POIType> selectedSet,
  ) {
    return FilterChipBar<POIType>(
      wrap: true,
      options: [
        for (final type in types)
          FilterChipOption(
            value: type,
            label: type.displayName(l10n),
            icon: type.icon,
          ),
      ],
      selected: selectedSet,
      onToggled: _toggleType,
    );
  }

  Widget _buildOutdoorSeatingSwitch(AppLocalizations l10n) {
    return SwitchListTile(
      controlAffinity: ListTileControlAffinity.leading,
      contentPadding: EdgeInsets.zero,
      dense: true,
      title: Text(l10n.filterOutdoorSeating),
      value: outdoorSeatingOnly,
      onChanged: onOutdoorSeatingChanged,
    );
  }
}
