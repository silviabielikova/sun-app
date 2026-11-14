import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../types/result.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/model/app_user.dart';
import 'favourites_repository.dart';

class SupabaseFavouritesRepository implements FavouritesRepository {
  SupabaseFavouritesRepository({
    required SupabaseClient client,
    required AuthRepository authRepository,
  }) : _client = client,
       _authRepository = authRepository {
    _userSub = _authRepository.userChanges.listen(_onUserChanged);
    _onUserChanged(_authRepository.currentUser);
  }

  static const _table = 'favourite_pois';

  final SupabaseClient _client;
  final AuthRepository _authRepository;
  late final StreamSubscription<AppUser?> _userSub;

  final _controller = StreamController<Set<String>>.broadcast();
  final _pending = <String>{};
  Set<String> _ids = const {};
  String? _userId;

  @override
  Set<String> get ids => _ids;

  @override
  Stream<Set<String>> get changes => _controller.stream;

  @override
  bool isFavourite(String poiId) => _ids.contains(poiId);

  Future<void> _onUserChanged(AppUser? user) async {
    if (user?.id == _userId) return;

    _userId = user?.id;
    _pending.clear();
    _emit(const {});

    if (user == null) return;

    final result = await _fetchAll();
    if (_userId != user.id) return;

    switch (result) {
      case Ok<Set<String>>():
        _emit(result.value);
      case Error<Set<String>>():
        debugPrint('Loading favourites failed: ${result.error}');
    }
  }

  @override
  Future<Result<void>> toggle(String poiId) async {
    final userId = _userId;
    if (userId == null) {
      return Result.error(const FavouritesException('Not logged in'));
    }
    if (!_pending.add(poiId)) return Result.ok(null);

    final wasFavourite = _ids.contains(poiId);
    _set(poiId, !wasFavourite);

    final result = wasFavourite ? await _remove(poiId) : await _add(poiId);

    if (_userId != userId) return result;
    _pending.remove(poiId);

    if (result is Error<void>) _set(poiId, wasFavourite);
    return result;
  }

  Future<Result<Set<String>>> _fetchAll() => _run(() async {
    final rows = await _client.from(_table).select('poi_id');
    return rows.map((row) => row['poi_id'] as String).toSet();
  });

  Future<Result<void>> _add(String poiId) => _run(() async {
    await _client.from(_table).upsert({'poi_id': poiId});
  });

  Future<Result<void>> _remove(String poiId) => _run(() async {
    await _client.from(_table).delete().eq('poi_id', poiId);
  });

  void _set(String poiId, bool favourite) =>
      _emit(favourite ? {..._ids, poiId} : ({..._ids}..remove(poiId)));

  void _emit(Set<String> ids) {
    _ids = Set.unmodifiable(ids);
    _controller.add(_ids);
  }

  Future<Result<T>> _run<T>(Future<T> Function() action) async {
    try {
      return Result.ok(await action());
    } catch (e) {
      debugPrint('FAVOURITES ERROR: ${e.runtimeType}: $e');
      return Result.error(FavouritesException(e));
    }
  }

  void dispose() {
    _userSub.cancel();
    _controller.close();
  }
}
