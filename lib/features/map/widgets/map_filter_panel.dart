import 'package:flutter/material.dart';
import 'package:flutter_test_project/features/poi/model/poi_type.dart';

class MapFilterPanel extends StatelessWidget {
  const MapFilterPanel({
    super.key
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in POIType.values)
                  FilterChip(
                    label: Text(type.toString()),
                    onSelected: (_) => {},
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('My favourites only'),
              value: false,
              onChanged: (_) => {},
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('With outdoor seating'),
              value: false,
              onChanged: (_) => {},
            ),
          ],
        ),
      ),
    );
  }
}