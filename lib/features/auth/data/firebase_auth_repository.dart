import 'package:final_proyect/features/auth/data/auth_error_mapper.dart';
import 'package:final_proyect/features/auth/domain/app_user.dart';
import 'package:final_proyect/features/auth/domain/auth_failure.dart';
import 'package:final_proyect/features/auth/domain/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Firebase keeps the session on the phone; the app stores no credentials.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AppUser?> watchUser() => _auth.userChanges().map(_toAppUser);

  @override
  AppUser? get currentUser => _toAppUser(_auth.currentUser);

  static AppUser? _toAppUser(User? user) => user == null
      ? null
      : AppUser(id: user.uid, email: user.email, displayName: user.displayName);

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(
        () =>
            _auth.signInWithEmailAndPassword(email: email, password: password),
      );

  @override
  Future<RegistrationResult> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    final credential = await _guard(
      () => _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ),
    );
    try {
      await _guard(() async {
        await credential.user!.updateDisplayName(displayName);
        await credential.user!.reload();
      });
    } on AuthException {
      return RegistrationResult.nameNotSaved;
    }
    return RegistrationResult.complete;
  }

  @override
  Future<void> sendPasswordReset({
    required String email,
    required String languageCode,
  }) async {
    try {
      await _guard(() async {
        // Language of the email Firebase sends.
        await _auth.setLanguageCode(languageCode);
        await _auth.sendPasswordResetEmail(email: email);
      });
    } on AuthException catch (error) {
      // Only happens if email enumeration protection is off. Reporting it
      // would reveal which emails have accounts.
      if (error.failure != AuthFailure.invalidCredentials) rethrow;
    }
  }

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  @override
  Future<void> reauthenticate({required String password}) => _guard(() async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AuthException(AuthFailure.unknown);
    }
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
  });

  @override
  Future<void> deleteAccount() => _guard(() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException(AuthFailure.unknown);
    await user.delete();
  });

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseAuthException catch (error) {
      final failure = authFailureFromCode(error.code);
      // The code only: messages can contain the email address.
      if (failure == AuthFailure.unknown && kDebugMode) {
        debugPrint('Unmapped auth error code: ${error.code}');
      }
      throw AuthException(failure);
    } on AuthException {
      rethrow;
    } on Exception {
      if (kDebugMode) debugPrint('Unexpected auth error.');
      throw const AuthException(AuthFailure.unknown);
    }
  }
}
