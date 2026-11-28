import 'package:final_proyect/app/router.dart';
import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/features/auth/presentation/login_screen.dart';
import 'package:final_proyect/features/auth/presentation/register_screen.dart';
import 'package:final_proyect/features/chords/presentation/chords_screen.dart';
import 'package:final_proyect/features/friends/presentation/ranking_screen.dart';
import 'package:final_proyect/features/home/presentation/home_screen.dart';
import 'package:final_proyect/features/intervals/presentation/intervals_screen.dart';
import 'package:final_proyect/features/note_reading/presentation/note_reading_screen.dart';
import 'package:final_proyect/features/profile/presentation/component_gallery_screen.dart';
import 'package:final_proyect/features/profile/presentation/profile_screen.dart';
import 'package:final_proyect/features/progress/presentation/results_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  setUp(useEmptyPreferences);

  testWidgets('log in and registration are reachable', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester);

    await tapText(tester, 'Create an account');
    expect(find.byType(RegisterScreen), findsOneWidget);

    await tapText(tester, 'Back to log in');
    expect(find.byType(LoginScreen), findsOneWidget);

    await tapText(tester, 'Create an account');
    await systemBack(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('bottom navigation reaches every tab', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester);
    await tapText(tester, 'Preview the app');
    expect(find.byType(HomeScreen), findsOneWidget);

    await tapText(tester, 'Ranking');
    expect(find.byType(RankingScreen), findsOneWidget);

    await tapText(tester, 'Profile');
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tapText(tester, 'Learn');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  const exercises = {
    'Note reading': NoteReadingScreen,
    'Intervals': IntervalsScreen,
    'Chords': ChordsScreen,
  };

  for (final MapEntry(key: title, value: screen) in exercises.entries) {
    testWidgets('$title opens full screen and leads to results', (
      tester,
    ) async {
      useDeviceLocale(tester, 'en');
      await pumpApp(tester);
      await tapText(tester, 'Preview the app');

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

  testWidgets('profile opens the log in and debug component screens', (
    tester,
  ) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester);
    await tapText(tester, 'Preview the app');
    await tapText(tester, 'Profile');

    // The gallery has an endless spinner, so it can't "settle".
    await tester.ensureVisible(find.text('UI components'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('UI components'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ComponentGalleryScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(ProfileScreen), findsOneWidget);

    await tapText(tester, 'Open log in screen');
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('an unknown route offers a way back', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(LoginScreen)),
    );
    container.read(routerProvider).go('/missing');
    await tester.pumpAndSettle();
    expect(find.text('Screen not found'), findsOneWidget);

    await tapText(tester, 'Back to Learn');
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(container.read(routerProvider).state.uri.toString(), Routes.learn);
  });
}
