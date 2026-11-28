import 'package:final_proyect/core/settings/language_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

class _FailingStore implements LanguageStore {
  @override
  String? read() => null;

  @override
  Future<void> write(String languageCode) async =>
      throw Exception('storage unavailable');
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  setUp(useEmptyPreferences);

  testWidgets('follows the phone language', (tester) async {
    useDeviceLocale(tester, 'es');
    await pumpApp(tester);

    expect(find.text('Explorar la app'), findsOneWidget);
  });

  testWidgets('falls back to English', (tester) async {
    useDeviceLocale(tester, 'fr');
    await pumpApp(tester);

    expect(find.text('Preview the app'), findsOneWidget);
  });

  testWidgets('switching updates all text, including Material strings', (
    tester,
  ) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester);

    await tapText(tester, 'Español');
    expect(find.text('Explorar la app'), findsOneWidget);
    expect(find.text('Preview the app'), findsNothing);

    await tapText(tester, 'Explorar la app');
    for (final label in ['Aprender', 'Clasificación', 'Perfil']) {
      expect(find.text(label), findsOneWidget);
    }

    await tapText(tester, 'Acordes');
    final context = tester.element(find.byType(CloseButton));
    expect(MaterialLocalizations.of(context).closeButtonTooltip, 'Cerrar');
  });

  testWidgets('the choice survives a restart and beats the phone language', (
    tester,
  ) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester);
    await tapText(tester, 'Español');

    // A new store and a new app read what was saved.
    await pumpApp(tester);
    expect(find.text('Explorar la app'), findsOneWidget);

    await tapText(tester, 'English');
    useDeviceLocale(tester, 'es');
    await pumpApp(tester);
    expect(find.text('Preview the app'), findsOneWidget);
  });

  testWidgets('the switch in Profile works and keeps the current tab', (
    tester,
  ) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester);
    await tapText(tester, 'Preview the app');
    await tapText(tester, 'Profile');

    await tapText(tester, 'Español');
    expect(find.text('Perfil y estadísticas'), findsOneWidget);
  });

  testWidgets('an unsupported saved value is ignored', (tester) async {
    useDeviceLocale(tester, 'es');
    final store = MemoryLanguageStore();
    await store.write('xx');
    await pumpApp(tester, store: store);

    expect(find.text('Explorar la app'), findsOneWidget);
  });

  testWidgets('the language still changes if saving fails', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester, store: _FailingStore());

    await tapText(tester, 'Español');
    expect(find.text('Explorar la app'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
