import 'package:flutter_test_project/types/geo_bounds.dart';

sealed class PoiScope {
  const PoiScope();
}

class NoPois extends PoiScope {
  const NoPois();
}

class FavouritePois extends PoiScope {
  const FavouritePois();
}

class PoisInBounds extends PoiScope {
  const PoisInBounds(this.bounds);

  final GeoBounds bounds;
}