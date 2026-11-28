/// Authentication errors the UI knows how to explain.
enum AuthFailure {
  /// Wrong email or password. Deliberately doesn't say which.
  invalidCredentials,
  emailInUse,
  invalidEmail,
  weakPassword,
  userDisabled,
  tooManyRequests,
  network,

  /// Email/password sign-in is turned off in the Firebase console.
  notAllowed,
  unknown,
}

class AuthException implements Exception {
  const AuthException(this.failure);

  final AuthFailure failure;

  @override
  String toString() => 'AuthException(${failure.name})';
}
