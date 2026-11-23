import 'package:flutter/material.dart';

@immutable
class FilterChipOption<T> {
  const FilterChipOption({
    required this.value,
    required this.label,
    this.icon,
    this.avatar,
  });

  final T value;
  final String label;
  final IconData? icon;
  final Widget? avatar;
}

class FilterChipBar<T> extends StatelessWidget {
  const FilterChipBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggled,
    this.wrap = false,
    this.center = false,
  });

  final List<FilterChipOption<T>> options;
  final Set<T> selected;
  final ValueChanged<T> onToggled;
  final bool wrap;
  final bool center;

  Widget _buildChip(FilterChipOption<T> option) {
    return FilterChip(
      avatar:
          option.avatar ??
          (option.icon == null ? null : Icon(option.icon, size: 18)),
      label: Text(option.label),
      visualDensity: VisualDensity.compact,
      selected: selected.contains(option.value),
      onSelected: (_) => onToggled(option.value),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (wrap) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final option in options) _buildChip(option)],
      );
    }

    return SizedBox(
      height: 48,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: center ? constraints.maxWidth : 0,
            ),
            child: Row(
              mainAxisAlignment: center
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                for (var i = 0; i < options.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  _buildChip(options[i]),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
