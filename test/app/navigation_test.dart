import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/features/auth/presentation/login_screen.dart';
import 'package:final_proyect/features/auth/presentation/register_screen.dart';
import 'package:final_proyect/features/auth/presentation/reset_password_screen.dart';
import 'package:final_proyect/features/chords/presentation/chords_screen.dart';
import 'package:final_proyect/features/friends/presentation/ranking_screen.dart';
import 'package:final_proyect/features/home/presentation/home_screen.dart';
import 'package:final_proyect/features/intervals/presentation/intervals_screen.dart';
import 'package:final_proyect/features/note_reading/presentation/note_reading_screen.dart';
import 'package:final_proyect/features/profile/presentation/component_gallery_screen.dart';
import 'package:final_proyect/features/profile/presentation/profile_screen.dart';
import 'package:final_proyect/features/progress/presentation/results_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/pump_app.dart';

Future<void> systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  setUp(useEmptyPreferences);

  Future<void> pumpSignedIn(WidgetTester tester) =>
      pumpApp(tester, auth: FakeAuthRepository(user: testUser));

  testWidgets('log in, registration and reset are reachable', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester);

    await tapText(tester, 'Create an account');
    expect(find.byType(RegisterScreen), findsOneWidget);

    await tapText(tester, 'Back to log in');
    expect(find.byType(LoginScreen), findsOneWidget);

    await tapText(tester, 'Create an account');
    await systemBack(tester);
    expect(find.byType(LoginScreen), findsOneWidget);

    await tapText(tester, 'Forgot password?');
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
    await systemBack(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('bottom navigation reaches every tab', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpSignedIn(tester);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tapText(tester, 'Ranking');
    expect(find.byType(RankingScreen), findsOneWidget);

    await tapText(tester, 'Profile');
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tapText(tester, 'Learn');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Note reading opens full screen from Learn', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpSignedIn(tester);

    await tapText(tester, 'Note reading');
    expect(find.byType(NoteReadingScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await systemBack(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Intervals opens full screen from Learn', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpSignedIn(tester);

    await tapText(tester, 'Intervals');
    expect(find.byType(IntervalsScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await systemBack(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  const exercises = {'Chords': ChordsScreen};

  for (final MapEntry(key: title, value: screen) in exercises.entries) {
    testWidgets('$title opens full screen and leads to results', (
      tester,
    ) async {
      useDeviceLocale(tester, 'en');
      await pumpSignedIn(tester);

      await tapText(tester, title);
      expect(find.byType(screen), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);

      await tapText(tester, title);
      await systemBack(tester);
      expect(find.byType(HomeScreen), findsOneWidget);

      await tapText(tester, title);
      await tapText(tester, 'Preview results screen');
      expect(find.byType(ResultsScreen), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tapText(tester, 'Back to Learn');
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(ResultsScreen), findsNothing);
    });
  }

  testWidgets('profile opens the debug component screen', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpSignedIn(tester);
    await tapText(tester, 'Profile');

    // The gallery has an endless spinner, so it can't "settle".
    await tester.ensureVisible(find.text('UI components'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('UI components'));
    await pumpFrames(tester);
    expect(find.byType(ComponentGalleryScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);
  });

  testWidgets('profile shows the credits and licenses', (tester) async {
    useDeviceLocale(tester, 'es');
    await pumpSignedIn(tester);
    await tapText(tester, 'Perfil');

    await tester.ensureVisible(find.text('Créditos y licencias'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Créditos y licencias'));
    // The license list loads in the background.
    await pumpFrames(tester);

    expect(find.byType(LicensePage), findsOneWidget);
    expect(find.textContaining('Alexander Holm'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('an unknown route offers a way back', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpSignedIn(tester);

    routerOf(tester).go('/missing');
    await tester.pumpAndSettle();
    expect(find.text('Screen not found'), findsOneWidget);

    await tapText(tester, 'Back to Learn');
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(routerOf(tester).state.uri.toString(), Routes.learn);
  });
}
