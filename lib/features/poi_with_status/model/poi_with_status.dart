import 'package:flutter/foundation.dart';

import '../../poi/model/poi.dart';

@immutable
class PoiWithStatus {
  const PoiWithStatus({
    required this.poi,
    required this.isFavourite,
    this.isInShade,
  });

  final POI poi;
  final bool isFavourite;
  final bool? isInShade;

  String get id => poi.id;

  @override
  bool operator ==(Object other) =>
      other is PoiWithStatus &&
      other.poi == poi &&
      other.isFavourite == isFavourite &&
      other.isInShade == isInShade;

  @override
  int get hashCode => Object.hash(poi, isFavourite, isInShade);

  PoiWithStatus copyWith({bool? isFavourite, bool? isInShade}) => PoiWithStatus(
    poi: poi,
    isFavourite: isFavourite ?? this.isFavourite,
    isInShade: isInShade ?? this.isInShade,
  );

  @override
  String toString() {
    return 'PoiWithStatus{poi: ${poi.name}, isFavourite: $isFavourite, isInShade: $isInShade}';
  }
}
