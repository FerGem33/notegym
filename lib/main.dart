import 'package:final_proyect/app/app.dart';
import 'package:final_proyect/core/credits.dart';
import 'package:final_proyect/core/settings/language_store.dart';
import 'package:final_proyect/core/settings/locale_controller.dart';
import 'package:final_proyect/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerAssetLicenses();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  LanguageStore languageStore;
  try {
    languageStore = await PreferencesLanguageStore.load();
  } on Exception {
    languageStore = MemoryLanguageStore();
  }

  runApp(
    ProviderScope(
      overrides: [languageStoreProvider.overrideWithValue(languageStore)],
      child: const App(),
    ),
  );
}
