import 'package:final_proyect/core/settings/language_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_auth_repository.dart';
import '../helpers/pump_app.dart';

class _FailingStore implements LanguageStore {
  @override
  String? read() => null;

  @override
  Future<void> write(String languageCode) async =>
      throw Exception('storage unavailable');
}

void main() {
  setUp(useEmptyPreferences);

  testWidgets('follows the phone language', (tester) async {
    useDeviceLocale(tester, 'es');
    await pumpApp(tester);

    expect(find.text('Crear una cuenta'), findsOneWidget);
  });

  testWidgets('falls back to English', (tester) async {
    useDeviceLocale(tester, 'fr');
    await pumpApp(tester);

    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('switching updates all text, including Material strings', (
    tester,
  ) async {
    useDeviceLocale(tester, 'en');
    final auth = FakeAuthRepository();
    await pumpApp(tester, auth: auth);

    await tapText(tester, 'Español');
    expect(find.text('Crear una cuenta'), findsOneWidget);
    expect(find.text('Create an account'), findsNothing);

    auth.emit(testUser);
    await tester.pumpAndSettle();
    for (final label in ['Aprender', 'Clasificación', 'Perfil']) {
      expect(find.text(label), findsOneWidget);
    }

    await tapText(tester, 'Clave de sol');
    final context = tester.element(find.byType(BackButton));
    expect(MaterialLocalizations.of(context).backButtonTooltip, 'Atrás');
  });

  testWidgets('the choice survives a restart and beats the phone language', (
    tester,
  ) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester);
    await tapText(tester, 'Español');

    // A new store and a new app read what was saved.
    await pumpApp(tester);
    expect(find.text('Crear una cuenta'), findsOneWidget);

    await tapText(tester, 'English');
    useDeviceLocale(tester, 'es');
    await pumpApp(tester);
    expect(find.text('Create an account'), findsOneWidget);
  });

  testWidgets('the switch in Profile works and keeps the current tab', (
    tester,
  ) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester, auth: FakeAuthRepository(user: testUser));
    await tapText(tester, 'Profile');

    await tapText(tester, 'Español');
    expect(find.text('Perfil y estadísticas'), findsOneWidget);
  });

  testWidgets('an unsupported saved value is ignored', (tester) async {
    useDeviceLocale(tester, 'es');
    final store = MemoryLanguageStore();
    await store.write('xx');
    await pumpApp(tester, store: store);

    expect(find.text('Crear una cuenta'), findsOneWidget);
  });

  testWidgets('the language still changes if saving fails', (tester) async {
    useDeviceLocale(tester, 'en');
    await pumpApp(tester, store: _FailingStore());

    await tapText(tester, 'Español');
    expect(find.text('Crear una cuenta'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
