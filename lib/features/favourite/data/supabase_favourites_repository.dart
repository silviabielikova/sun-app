import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../types/result.dart';
import 'favourites_repository.dart';

class SupabaseFavouritesRepository implements FavouritesRepository {
  SupabaseFavouritesRepository(this._client);

  final SupabaseClient _client;

  static const _table = 'favourite_pois';

  @override
  Future<Result<Set<String>>> getAll() {
    return _run(() async {
      final rows = await _client.from(_table).select('poi_id');
      return rows.map((row) => row['poi_id'] as String).toSet();
    });
  }

  @override
  Future<Result<void>> add(String poiId) {
    return _run(() async {
      await _client.from(_table).upsert({'poi_id': poiId});
    });
  }

  @override
  Future<Result<void>> remove(String poiId) {
    return _run(() async {
      await _client.from(_table).delete().eq('poi_id', poiId);
    });
  }

  Future<Result<T>> _run<T>(Future<T> Function() action) async {
    try {
      return Result.ok(await action());
    } catch (e) {
      debugPrint('FAVOURITES ERROR: ${e.runtimeType}: $e');
      return Result.error(FavouritesException(e));
    }
  }
}
