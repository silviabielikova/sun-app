import '../../../types/result.dart';

abstract class FavouritesRepository {
  Set<String> get ids;
  Stream<Set<String>> get changes;
  bool isFavourite(String poiId);
  Future<Result<void>> toggle(String poiId);
}

class FavouritesException implements Exception {
  const FavouritesException([this.cause]);

  final Object? cause;

  @override
  String toString() => 'FavouritesException($cause)';
}
