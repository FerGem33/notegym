import 'package:final_proyect/features/auth/domain/app_user.dart';

enum RegistrationResult {
  complete,

  /// The account exists and is signed in, but the name wasn't saved.
  nameNotSaved,
}

/// Every method that can fail throws an [AuthException].
abstract interface class AuthRepository {
  /// Emits the saved session first, then every sign-in, sign-out and profile
  /// change. Null means signed out.
  Stream<AppUser?> watchUser();

  /// The signed-in account right now, including changes made a moment ago.
  AppUser? get currentUser;

  Future<void> signIn({required String email, required String password});

  /// Creating the account also signs in, before the name is saved.
  Future<RegistrationResult> register({
    required String displayName,
    required String email,
    required String password,
  });

  /// Succeeds whether or not an account exists for [email].
  Future<void> sendPasswordReset({
    required String email,
    required String languageCode,
  });

  Future<void> signOut();

  /// Confirms the signed-in user's password. Required just before
  /// [deleteAccount].
  Future<void> reauthenticate({required String password});

  /// Deletes the account and signs out. Stored data must be deleted first,
  /// while the user can still reach it.
  Future<void> deleteAccount();
}
