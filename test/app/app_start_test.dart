import 'package:final_proyect/features/auth/presentation/login_screen.dart';
import 'package:final_proyect/features/auth/presentation/splash_screen.dart';
import 'package:final_proyect/features/home/presentation/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/pump_app.dart';

void main() {
  setUp(useEmptyPreferences);

  testWidgets('starts signed out on Log in with the dark theme', (
    tester,
  ) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Music Practice'), findsOneWidget);
    final theme = Theme.of(tester.element(find.byType(LoginScreen)));
    expect(theme.brightness, Brightness.dark);
    expect(theme.textTheme.bodyLarge?.fontFamily, 'Inter');
  });

  for (final (name, user, destination) in [
    ('signed-out', null, LoginScreen),
    ('saved', testUser, HomeScreen),
  ]) {
    testWidgets('waits on the splash screen, then opens the $name session', (
      tester,
    ) async {
      useDeviceLocale(tester, 'en');
      final auth = FakeAuthRepository(user: user, restored: false);
      await pumpApp(tester, auth: auth, settle: false);
      await pumpFrames(tester);

      expect(find.byType(SplashScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);

      auth.restore();
      await tester.pumpAndSettle();
      expect(find.byType(destination), findsOneWidget);
    });
  }

  testWidgets('a session error can be retried', (tester) async {
    useDeviceLocale(tester, 'en');
    final auth = FakeAuthRepository(user: testUser)..sessionFails = true;
    await pumpApp(tester, auth: auth);

    expect(find.text("Couldn't load your session"), findsOneWidget);

    auth.sessionFails = false;
    await tapText(tester, 'Try again');
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
