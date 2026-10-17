import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../types/result.dart';
import '../model/app_user.dart';
import '../model/auth_failure.dart';
import 'auth_repository.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._auth);

  final GoTrueClient _auth;

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  @override
  Stream<AppUser?> get userChanges =>
      _auth.onAuthStateChange.map((state) => _toAppUser(state.session?.user));

  @override
  Future<Result<AppUser>> signUp({
    required String email,
    required String password,
  }) {
    return _run(() async {
      final response = await _auth.signUp(email: email, password: password);
      return _requireUser(response.user);
    });
  }

  @override
  Future<Result<AppUser>> signIn({
    required String email,
    required String password,
  }) {
    return _run(() async {
      final response = await _auth.signInWithPassword(
        email: email,
        password: password,
      );
      return _requireUser(response.user);
    });
  }

  @override
  Future<Result<void>> signOut() => _run(() => _auth.signOut());

  Future<Result<T>> _run<T>(Future<T> Function() action) async {
    try {
      return Result.ok(await action());
    } catch (e) {
      debugPrint('AUTH ERROR: ${e.runtimeType}: $e');
      return Result.error(AuthFailureException(_mapFailure(e)));
    }
  }

  AppUser _requireUser(User? user) {
    final appUser = _toAppUser(user);
    if (appUser == null) throw StateError('Auth response contained no user');
    return appUser;
  }

  AppUser? _toAppUser(User? user) =>
      user == null ? null : AppUser(id: user.id, email: user.email);

  AuthFailure _mapFailure(Object error) {
    if (error is AuthWeakPasswordException) return AuthFailure.weakPassword;
    if (error is AuthRetryableFetchException) return AuthFailure.network;
    if (error is AuthException) {
      return switch (error.code) {
        'invalid_credentials' => AuthFailure.invalidCredentials,
        'user_already_exists' || 'email_exists' => AuthFailure.emailAlreadyUsed,
        'weak_password' => AuthFailure.weakPassword,
        _ => AuthFailure.unknown,
      };
    }
    if (error is SocketException) return AuthFailure.network;
    return AuthFailure.unknown;
  }
}
