import '../../../types/result.dart';

abstract class FavouritesRepository {
  Future<Result<Set<String>>> getAll();

  Future<Result<void>> add(String poiId);

  Future<Result<void>> remove(String poiId);
}

class FavouritesException implements Exception {
  const FavouritesException([this.cause]);

  final Object? cause;

  @override
  String toString() => 'FavouritesException($cause)';
}
