import 'package:flutter/material.dart';

import '../model/search_result.dart';
import 'geo_result_item.dart';

class GeoResultsList extends StatelessWidget {
  const GeoResultsList({super.key, required this.results, required this.onTap});

  final List<SearchResult> results;
  final ValueChanged<SearchResult> onTap;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      itemCount: results.length,
      itemBuilder: (_, i) {
        final result = results[i];
        debugPrint(result.toString());
        return GeoResultItem(result: result, onTap: onTap);
      },
    );
  }
}
