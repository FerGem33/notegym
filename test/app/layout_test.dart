import 'package:final_proyect/app/router.dart';
import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/features/auth/presentation/login_screen.dart';
import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

const _routes = [
  Routes.login,
  Routes.register,
  Routes.learn,
  Routes.noteReading,
  Routes.intervals,
  Routes.chords,
  Routes.results,
  Routes.ranking,
  Routes.profile,
  Routes.componentGallery,
  '/missing',
];

/// Loads the bundled font so text is measured as on the phone.
Future<void> _loadFont() async {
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
        await pumpApp(tester);

        final router = ProviderScope.containerOf(
          tester.element(find.byType(LoginScreen)),
        ).read(routerProvider);

        for (final route in _routes) {
          router.go(route);
          // Not pumpAndSettle: the gallery spinner never stops.
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));
          expect(tester.takeException(), isNull, reason: route);
        }
      });
    }
  }
}
