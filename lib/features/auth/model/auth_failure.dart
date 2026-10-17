enum AuthFailure {
  invalidCredentials,
  emailAlreadyUsed,
  weakPassword,
  network,
  unknown,
}

class AuthFailureException implements Exception {
  const AuthFailureException(this.failure);

  final AuthFailure failure;

  @override
  String toString() => 'AuthFailureException($failure)';
}