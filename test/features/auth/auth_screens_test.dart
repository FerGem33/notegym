import 'dart:async';

import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/features/auth/domain/auth_failure.dart';
import 'package:final_proyect/features/auth/domain/auth_repository.dart';
import 'package:final_proyect/features/auth/presentation/login_screen.dart';
import 'package:final_proyect/features/auth/presentation/register_screen.dart';
import 'package:final_proyect/features/home/presentation/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/fake_auth_repository.dart';
import '../../helpers/pump_app.dart';

const _password = 'secret123';

Finder field(String label) => find.descendant(
  of: find.ancestor(
    of: find.text(label),
    matching: find.byWidgetPredicate(
      (widget) => widget.runtimeType.toString() == 'AppTextField',
    ),
  ),
  matching: find.byType(TextField),
);

Future<void> type(WidgetTester tester, String label, String value) async {
  await tester.ensureVisible(field(label));
  await tester.enterText(field(label), value);
  await tester.pump();
}

Future<void> submit(WidgetTester tester) async {
  final button = find.byType(FilledButton);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await pumpFrames(tester);
}

Future<FakeAuthRepository> openApp(WidgetTester tester) async {
  useDeviceLocale(tester, 'en');
  final auth = FakeAuthRepository();
  await pumpApp(tester, auth: auth);
  return auth;
}

Future<void> fillRegistration(WidgetTester tester) async {
  await type(tester, 'Display name', '  Ana  ');
  await type(tester, 'Email', ' ana@example.com ');
  await type(tester, 'Password', _password);
  await type(tester, 'Confirm password', _password);
}

void main() {
  setUp(useEmptyPreferences);

  group('Log in', () {
    testWidgets('empty and malformed values never reach the server', (
      tester,
    ) async {
      final auth = await openApp(tester);

      await submit(tester);
      expect(find.text('This field is required.'), findsNWidgets(2));

      await type(tester, 'Email', 'ana');
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      await submit(tester);
      expect(auth.calls, isEmpty);
    });

    testWidgets('signs in with a trimmed email and an untouched password', (
      tester,
    ) async {
      final auth = await openApp(tester);
      await type(tester, 'Email', ' ana@example.com ');
      await type(tester, 'Password', ' pass ');
      await submit(tester);

      expect(auth.calls, ['signIn ana@example.com  pass ']);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('shows loading and blocks a second request', (tester) async {
      final auth = await openApp(tester);
      auth.gate = Completer();
      await type(tester, 'Email', 'ana@example.com');
      await type(tester, 'Password', _password);
      await submit(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      expect(tester.widget<TextField>(field('Email')).enabled, isFalse);
      for (final label in ['Forgot password?', 'Create an account']) {
        final link = tester.widget<TextButton>(
          find.widgetWithText(TextButton, label),
        );
        expect(link.onPressed, isNull, reason: label);
      }
      await tester.tap(find.byType(FilledButton));
      expect(auth.calls, hasLength(1));

      auth.gate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    for (final (failure, message) in [
      (AuthFailure.invalidCredentials, 'Incorrect email or password.'),
      (AuthFailure.network, 'No connection.'),
    ]) {
      testWidgets('explains ${failure.name} and clears it on edit', (
        tester,
      ) async {
        final auth = await openApp(tester);
        auth.failure = failure;
        await type(tester, 'Email', 'ana@example.com');
        await type(tester, 'Password', _password);
        await submit(tester);

        expect(find.textContaining(message), findsOneWidget);
        expect(find.byType(LoginScreen), findsOneWidget);

        await type(tester, 'Password', 'other');
        expect(find.textContaining(message), findsNothing);
      });
    }

    testWidgets('the password can be shown and hidden', (tester) async {
      await openApp(tester);
      bool obscured() =>
          tester.widget<TextField>(field('Password')).obscureText;

      expect(obscured(), isTrue);
      await tapFinder(tester, find.byTooltip('Show password'));
      expect(obscured(), isFalse);
      // The keyboard must not learn it, even while visible.
      final visible = tester.widget<TextField>(field('Password'));
      expect(visible.enableSuggestions, isFalse);
      expect(visible.autocorrect, isFalse);
      await tapFinder(tester, find.byTooltip('Hide password'));
      expect(obscured(), isTrue);
    });

    testWidgets('a server error doesn\'t follow to Registration', (
      tester,
    ) async {
      final auth = await openApp(tester);
      auth.failure = AuthFailure.network;
      await type(tester, 'Email', 'ana@example.com');
      await type(tester, 'Password', _password);
      await submit(tester);

      await tapText(tester, 'Create an account');
      expect(find.textContaining('No connection.'), findsNothing);
    });
  });

  group('Registration', () {
    Future<FakeAuthRepository> openRegistration(WidgetTester tester) async {
      final auth = await openApp(tester);
      await tapText(tester, 'Create an account');
      return auth;
    }

    testWidgets('validates every field', (tester) async {
      final auth = await openRegistration(tester);

      await submit(tester);
      expect(find.text('This field is required.'), findsNWidgets(4));

      await type(tester, 'Display name', 'A');
      await type(tester, 'Password', 'abcdefgh');
      await type(tester, 'Confirm password', 'abc');
      expect(find.text('Use 2 to 24 characters.'), findsOneWidget);
      expect(find.text('Add a number.'), findsOneWidget);
      expect(find.text("The passwords don't match."), findsOneWidget);
      await submit(tester);
      expect(auth.calls, isEmpty);
    });

    testWidgets('stays until the name is saved, then opens Learn', (
      tester,
    ) async {
      final auth = await openRegistration(tester);
      auth.nameGate = Completer();
      await fillRegistration(tester);
      await submit(tester);

      // Already signed in, but still saving the name.
      expect(auth.user, isNotNull);
      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(find.byType(HomeScreen), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      // System back is ignored mid-request.
      await tester.binding.handlePopRoute();
      await pumpFrames(tester);
      expect(find.byType(RegisterScreen), findsOneWidget);

      auth.nameGate!.complete();
      await tester.pumpAndSettle();
      expect(auth.calls, ['register Ana ana@example.com $_password']);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);

      await tapText(tester, 'Profile');
      expect(find.text('Ana'), findsOneWidget);
      expect(find.text('ana@example.com'), findsOneWidget);
    });

    testWidgets('says so if only the name could not be saved', (tester) async {
      final auth = await openRegistration(tester);
      auth.registrationResult = RegistrationResult.nameNotSaved;
      await fillRegistration(tester);
      await submit(tester);
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(
        find.textContaining("your name couldn't be saved"),
        findsOneWidget,
      );
    });

    testWidgets('a duplicate email keeps the form with its values', (
      tester,
    ) async {
      final auth = await openRegistration(tester);
      auth.failure = AuthFailure.emailInUse;
      await fillRegistration(tester);
      await submit(tester);

      expect(find.textContaining('already exists'), findsOneWidget);
      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(
        tester.widget<TextField>(field('Display name')).controller!.text,
        '  Ana  ',
      );

      // The router isn't left waiting after a failed attempt.
      auth.emit(testUser);
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
    });
  });

  group('Reset password', () {
    testWidgets('starts with the typed email and answers neutrally', (
      tester,
    ) async {
      final auth = await openApp(tester);
      await type(tester, 'Email', 'ana@example.com');
      await tapText(tester, 'Forgot password?');
      await submit(tester);
      await tester.pumpAndSettle();

      expect(auth.calls, ['reset ana@example.com en']);
      expect(find.textContaining('If an account exists'), findsOneWidget);

      await type(tester, 'Email', 'other@example.com');
      expect(find.textContaining('If an account exists'), findsNothing);
    });

    testWidgets('sends the app language and reports being offline', (
      tester,
    ) async {
      final auth = await openApp(tester);
      await tapText(tester, 'Español');
      await tapText(tester, '¿Olvidaste tu contraseña?');
      auth.failure = AuthFailure.network;
      await type(tester, 'Correo electrónico', 'ana@example.com');
      await submit(tester);

      expect(auth.calls, ['reset ana@example.com es']);
      expect(find.textContaining('Sin conexión.'), findsOneWidget);
      expect(find.textContaining('Si existe una cuenta'), findsNothing);
    });

    testWidgets('rejects an invalid email', (tester) async {
      final auth = await openApp(tester);
      await tapText(tester, 'Forgot password?');
      await type(tester, 'Email', 'nope');
      await submit(tester);

      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(auth.calls, isEmpty);
    });
  });

  group('Session', () {
    testWidgets('log out returns to Log in and protects the app', (
      tester,
    ) async {
      useDeviceLocale(tester, 'en');
      final auth = FakeAuthRepository(user: testUser);
      await pumpApp(tester, auth: auth);
      await tapText(tester, 'Profile');
      await tapText(tester, 'Log out');

      expect(auth.calls, ['signOut']);
      expect(find.byType(LoginScreen), findsOneWidget);

      routerOf(tester).go(Routes.profile);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('losing the session closes a full screen exercise', (
      tester,
    ) async {
      useDeviceLocale(tester, 'en');
      final auth = FakeAuthRepository(user: testUser);
      await pumpApp(tester, auth: auth);
      await tapText(tester, 'Treble clef');

      auth.emit(null);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(CloseButton), findsNothing);
    });

    testWidgets('fields and password button are separate for screen readers', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await openApp(tester);

      expect(
        tester.getSemantics(field('Password')),
        isSemantics(label: 'Password', isTextField: true),
      );
      expect(find.bySemanticsLabel('Password'), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(IconButton)),
        isSemantics(isButton: true, isTextField: false),
      );
      semantics.dispose();
    });
  });
}
