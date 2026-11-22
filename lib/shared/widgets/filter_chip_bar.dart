import 'package:flutter/material.dart';

@immutable
class FilterChipOption<T> {
  const FilterChipOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

class FilterChipBar<T> extends StatelessWidget {
  const FilterChipBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onToggled,
  });

  final List<FilterChipOption<T>> options;
  final Set<T> selected;
  final ValueChanged<T> onToggled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final option = options[i];
          return FilterChip(
            avatar: option.icon == null ? null : Icon(option.icon, size: 18),
            label: Text(option.label),
            selected: selected.contains(option.value),
            onSelected: (_) => onToggled(option.value),
          );
        },
      ),
    );
  }
}
