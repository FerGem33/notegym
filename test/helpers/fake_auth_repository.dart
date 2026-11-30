import 'dart:async';

import 'package:final_proyect/features/auth/domain/app_user.dart';
import 'package:final_proyect/features/auth/domain/auth_failure.dart';
import 'package:final_proyect/features/auth/domain/auth_repository.dart';

const testUser = AppUser(id: '1', email: 'ana@example.com', displayName: 'Ana');

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.user, this.restored = true});

  AppUser? user;

  /// False delays the first session until [restore], like a slow start.
  bool restored;

  /// Thrown by the next requests while set.
  AuthFailure? failure;

  /// Holds requests open until completed, to check loading states.
  Completer<void>? gate;

  /// Holds the name save after the account already signed in.
  Completer<void>? nameGate;

  RegistrationResult registrationResult = RegistrationResult.complete;

  /// Set to make the session stream fail.
  bool sessionFails = false;

  final calls = <String>[];
  final _changes = StreamController<AppUser?>.broadcast();

  @override
  Stream<AppUser?> watchUser() => Stream.multi((listener) {
    if (sessionFails) {
      listener.addError(Exception('session'));
    } else if (restored) {
      listener.add(user);
    }
    final subscription = _changes.stream.listen(listener.add);
    listener.onCancel = subscription.cancel;
  });

  void restore() {
    restored = true;
    _changes.add(user);
  }

  void emit(AppUser? value) {
    user = value;
    _changes.add(value);
  }

  Future<void> _request(String call) async {
    calls.add(call);
    await gate?.future;
    if (failure case final failure?) throw AuthException(failure);
  }

  @override
  AppUser? get currentUser => user;

  @override
  Future<void> signIn({required String email, required String password}) async {
    await _request('signIn $email $password');
    emit(AppUser(id: '1', email: email, displayName: 'Ana'));
  }

  @override
  Future<RegistrationResult> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    await _request('register $displayName $email $password');
    emit(AppUser(id: '2', email: email));
    await nameGate?.future;
    if (registrationResult == RegistrationResult.complete) {
      emit(AppUser(id: '2', email: email, displayName: displayName));
    }
    return registrationResult;
  }

  @override
  Future<void> sendPasswordReset({
    required String email,
    required String languageCode,
  }) => _request('reset $email $languageCode');

  @override
  Future<void> signOut() async {
    await _request('signOut');
    emit(null);
  }

  /// The only password [reauthenticate] accepts.
  String password = 'secret123';

  /// Thrown by [deleteAccount] while set, after a good password.
  AuthFailure? deleteFailure;

  @override
  Future<void> reauthenticate({required String password}) async {
    await _request('reauthenticate');
    if (password != this.password) {
      throw const AuthException(AuthFailure.invalidCredentials);
    }
  }

  @override
  Future<void> deleteAccount() async {
    calls.add('deleteAccount');
    if (deleteFailure case final failure?) throw AuthException(failure);
    emit(null);
  }
}
