import 'package:flutter/material.dart';
import 'package:sun_app/features/geo_search/model/search_result.dart';

class GeoResultItem extends StatelessWidget {
  const GeoResultItem({
    super.key,
    required this.result,
    required this.onTap,
    this.trailing,
  });

  final SearchResult result;
  final ValueChanged<SearchResult> onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(result.title),
      subtitle: Text(result.subtitle),
      trailing: trailing,
      onTap: () => onTap(result),
    );
  }
}
