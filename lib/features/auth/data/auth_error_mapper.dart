import 'package:final_proyect/features/auth/domain/auth_failure.dart';

/// Translates a `FirebaseAuthException.code` into an [AuthFailure].
AuthFailure authFailureFromCode(String code) => switch (code) {
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' ||
  'INVALID_LOGIN_CREDENTIALS' => AuthFailure.invalidCredentials,
  'email-already-in-use' => AuthFailure.emailInUse,
  'invalid-email' => AuthFailure.invalidEmail,
  'weak-password' ||
  'password-does-not-meet-requirements' => AuthFailure.weakPassword,
  'user-disabled' => AuthFailure.userDisabled,
  'too-many-requests' => AuthFailure.tooManyRequests,
  'network-request-failed' => AuthFailure.network,
  'operation-not-allowed' => AuthFailure.notAllowed,
  _ => AuthFailure.unknown,
};
