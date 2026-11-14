import 'package:flutter/material.dart';

import '../model/search_result.dart';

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
        return ListTile(
          title: Text(result.title),
          subtitle: Text(result.subtitle),
          onTap: () => onTap(result),
        );
      },
    );
  }
}
