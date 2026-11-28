import 'dart:async';

import 'package:final_proyect/core/data/firestore_errors.dart';
import 'package:final_proyect/core/domain/data_failure.dart';
import 'package:final_proyect/features/auth/domain/auth_repository.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/profile/presentation/profile_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/fake_profile_repository.dart';
import '../../helpers/pump_app.dart';

Future<(FakeAuthRepository, FakeProfileRepository)> start(
  WidgetTester tester, {
  bool signedIn = false,
  FakeProfileRepository? profiles,
}) async {
  useDeviceLocale(tester, 'es');
  final auth = FakeAuthRepository(user: signedIn ? testUser : null);
  final repository = profiles ?? FakeProfileRepository();
  await pumpApp(tester, auth: auth, profiles: repository);
  return (auth, repository);
}

/// Registers through the controller the Registration screen uses.
Future<void> register(WidgetTester tester) async {
  final container = containerOf(tester);
  final subscription = container.listen(
    authFormProvider(AuthForm.register),
    (_, _) {},
  );
  unawaited(
    container
        .read(authFormProvider(AuthForm.register).notifier)
        .register(
          displayName: 'Nueva',
          email: 'nueva@example.com',
          password: 'secret123',
        )
        .whenComplete(subscription.close),
  );
  await tester.pump();
}

void main() {
  setUp(useEmptyPreferences);

  testWidgets('does nothing while signed out', (tester) async {
    final (_, profiles) = await start(tester);
    expect(profiles.calls, isEmpty);
  });

  testWidgets('runs for a restored session, with the shown language', (
    tester,
  ) async {
    final (_, profiles) = await start(tester, signedIn: true);
    expect(profiles.calls, ['1 Ana es']);
  });

  testWidgets('runs again on sign-in and on a language change', (tester) async {
    final (auth, profiles) = await start(tester);

    auth.emit(testUser);
    await tester.pumpAndSettle();
    expect(profiles.calls, ['1 Ana es']);

    // A profile update for the same user doesn't repeat it.
    auth.emit(testUser);
    await tester.pumpAndSettle();
    expect(profiles.calls, hasLength(1));

    await tapText(tester, 'Perfil');
    await tapText(tester, 'English');
    expect(profiles.calls.last, '1 Ana en');

    auth.emit(null);
    await tester.pumpAndSettle();
    auth.emit(testUser);
    await tester.pumpAndSettle();
    expect(profiles.calls, hasLength(3));
  });

  testWidgets('waits for registration to save the name', (tester) async {
    final (auth, profiles) = await start(tester);
    auth.nameGate = Completer();

    await register(tester);
    await tester.pumpAndSettle();
    // Signed in, but the name isn't saved yet.
    expect(auth.user, isNotNull);
    expect(profiles.calls, isEmpty);

    auth.nameGate!.complete();
    await tester.pumpAndSettle();
    expect(profiles.calls, ['2 Nueva es']);
  });

  testWidgets('keeps the chosen name when the account could not save it', (
    tester,
  ) async {
    final (auth, profiles) = await start(tester);
    auth.registrationResult = RegistrationResult.nameNotSaved;

    await register(tester);
    await tester.pumpAndSettle();

    expect(auth.currentUser!.displayName, isNull);
    expect(profiles.calls, ['2 Nueva es']);
  });

  testWidgets('another account never gets that unsaved name', (tester) async {
    final (auth, profiles) = await start(tester);
    auth.registrationResult = RegistrationResult.nameNotSaved;
    await register(tester);
    await tester.pumpAndSettle();

    auth.emit(null);
    await tester.pumpAndSettle();
    auth.emit(testUser);
    await tester.pumpAndSettle();

    expect(profiles.calls.last, '1 Ana es');
  });

  testWidgets('retries after being offline', (tester) async {
    final profiles = FakeProfileRepository()..failure = DataFailure.network;
    await start(tester, signedIn: true, profiles: profiles);
    expect(profiles.calls, hasLength(1));

    profiles.failure = null;
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(profiles.calls, hasLength(2));

    await tester.pump(const Duration(minutes: 5));
    expect(profiles.calls, hasLength(2));
  });

  testWidgets('does not retry when the rules reject it', (tester) async {
    final profiles = FakeProfileRepository()
      ..failure = DataFailure.permissionDenied;
    await start(tester, signedIn: true, profiles: profiles);

    await tester.pump(const Duration(minutes: 5));
    expect(profiles.calls, hasLength(1));
    // The app stays usable.
    expect(find.text('Aprender'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('retry delays grow up to a minute', () {
    const offline = DataException(DataFailure.network);
    expect(
      [for (var i = 0; i < 8; i++) profileSyncRetry(i, offline)!.inSeconds],
      [2, 4, 8, 16, 32, 60, 60, 60],
    );
    for (final failure in [
      DataFailure.permissionDenied,
      DataFailure.invalidData,
    ]) {
      expect(profileSyncRetry(0, DataException(failure)), isNull);
    }
  });

  test('Firestore errors map to app errors', () {
    expect(dataFailureFromCode('unavailable'), DataFailure.network);
    expect(
      dataFailureFromCode('permission-denied'),
      DataFailure.permissionDenied,
    );
    expect(dataFailureFromCode('anything'), DataFailure.unknown);
    expect(
      toDataException(const FormatException()).failure,
      DataFailure.invalidData,
    );
  });
}
