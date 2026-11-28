import 'package:final_proyect/features/auth/data/firebase_auth_repository.dart';
import 'package:final_proyect/features/auth/domain/app_user.dart';
import 'package:final_proyect/features/auth/domain/auth_failure.dart';
import 'package:final_proyect/features/auth/domain/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(FirebaseAuth.instance),
);

/// The current session. Loading until the saved one has been restored.
final sessionProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchUser(),
  // The splash screen offers a retry button instead.
  retry: (retryCount, error) => null,
);

/// True while an account is being created. Firebase signs in before the name
/// is saved, so the router waits for this before leaving Registration.
final registrationInProgressProvider =
    NotifierProvider<RegistrationInProgress, bool>(RegistrationInProgress.new);

class RegistrationInProgress extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

enum AuthForm { login, register, resetPassword, logOut }

class AuthFormState {
  const AuthFormState({this.isSubmitting = false, this.failure});

  final bool isSubmitting;
  final AuthFailure? failure;
}

final authFormProvider = NotifierProvider.autoDispose
    .family<AuthFormController, AuthFormState, AuthForm>(
      AuthFormController.new,
    );

/// Runs one form's request and tracks its progress and error.
class AuthFormController extends Notifier<AuthFormState> {
  AuthFormController(this.form);

  final AuthForm form;

  @override
  AuthFormState build() => const AuthFormState();

  AuthRepository get _repository => ref.read(authRepositoryProvider);

  Future<bool> signIn({required String email, required String password}) =>
      _run(() => _repository.signIn(email: email, password: password));

  /// Returns null if the account wasn't created.
  Future<RegistrationResult?> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    if (state.isSubmitting) return null;
    final inProgress = ref.read(registrationInProgressProvider.notifier);
    RegistrationResult? result;
    inProgress.set(true);
    try {
      await _run(() async {
        result = await _repository.register(
          displayName: displayName,
          email: email,
          password: password,
        );
      });
    } finally {
      inProgress.set(false);
    }
    return result;
  }

  Future<bool> sendPasswordReset({
    required String email,
    required String languageCode,
  }) => _run(
    () =>
        _repository.sendPasswordReset(email: email, languageCode: languageCode),
  );

  Future<bool> signOut() => _run(_repository.signOut);

  void clearFailure() {
    if (state.failure != null) state = const AuthFormState();
  }

  /// Returns true on success. Ignores calls while one is running.
  Future<bool> _run(Future<void> Function() action) async {
    if (state.isSubmitting) return false;
    state = const AuthFormState(isSubmitting: true);
    try {
      await action();
    } on AuthException catch (error) {
      if (ref.mounted) state = AuthFormState(failure: error.failure);
      return false;
    }
    // Signing in or out leaves the screen, which disposes this controller.
    if (ref.mounted) state = const AuthFormState();
    return true;
  }
}
