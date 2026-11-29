import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/features/auth/domain/auth_failure.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/pump_app.dart';

const _signedOutRoutes = [Routes.login, Routes.register, Routes.resetPassword];

const _signedInRoutes = [
  Routes.learn,
  Routes.noteReading,
  Routes.intervals,
  Routes.chords,
  Routes.results,
  Routes.ranking,
  Routes.profile,
  Routes.componentGallery,
  Routes.musicDemo,
  '/missing',
];

/// Submits an empty form so every validation message is on screen.
Future<void> _showFormErrors(WidgetTester tester) async {
  final button = find.byType(FilledButton);
  await tester.ensureVisible(button);
  await pumpFrames(tester);
  await tester.tap(button);
  await pumpFrames(tester);
}

/// Loads the bundled font so text is measured as on the phone.
Future<void> _loadFont() async {
  final music = FontLoader('Bravura')
    ..addFont(rootBundle.load('assets/fonts/Bravura.otf'));
  await music.load();
  final loader = FontLoader('Inter');
  for (final weight in ['Regular', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
  }
  await loader.load();
}

void main() {
  setUpAll(_loadFont);
  setUp(useEmptyPreferences);

  const sizes = {'narrow': Size(320, 640), 'landscape': Size(740, 360)};

  for (final language in ['en', 'es']) {
    for (final MapEntry(key: name, value: size) in sizes.entries) {
      testWidgets('no overflow: $language, $name, 2x text', (tester) async {
        useDeviceLocale(tester, language);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final auth = FakeAuthRepository();
        await pumpApp(tester, auth: auth);

        Future<void> visit(String route) async {
          routerOf(tester).go(route);
          // Not pumpAndSettle: the gallery spinner never stops.
          await pumpFrames(tester);
          expect(tester.takeException(), isNull, reason: route);
        }

        for (final route in _signedOutRoutes) {
          await visit(route);
          await _showFormErrors(tester);
          expect(tester.takeException(), isNull, reason: '$route errors');
        }

        // The longest error banner.
        auth.failure = AuthFailure.emailInUse;
        await visit(Routes.resetPassword);
        await tester.enterText(find.byType(TextField), 'ana@example.com');
        await _showFormErrors(tester);
        expect(tester.takeException(), isNull, reason: 'error banner');

        auth.emit(testUser);
        await pumpFrames(tester);
        for (final route in _signedInRoutes) {
          await visit(route);
        }
      });
    }
  }
}
