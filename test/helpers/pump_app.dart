import 'package:final_proyect/app/app.dart';
import 'package:final_proyect/core/settings/language_store.dart';
import 'package:final_proyect/core/settings/locale_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Gives the test empty device storage.
void useEmptyPreferences() {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
}

/// Starts the app the way main() does, without Firebase.
Future<void> pumpApp(WidgetTester tester, {LanguageStore? store}) async {
  final languageStore = store ?? await PreferencesLanguageStore.load();
  await tester.pumpWidget(
    ProviderScope(
      // A new key discards all state, like restarting the app.
      key: UniqueKey(),
      overrides: [languageStoreProvider.overrideWithValue(languageStore)],
      child: const App(),
    ),
  );
  await tester.pumpAndSettle();
}

void useDeviceLocale(WidgetTester tester, String languageCode) {
  tester.platformDispatcher.localesTestValue = [Locale(languageCode)];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}
