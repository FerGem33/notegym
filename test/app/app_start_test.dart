import 'package:final_proyect/features/auth/presentation/login_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  setUp(useEmptyPreferences);

  testWidgets('starts on the log in screen with the dark theme', (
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
}
