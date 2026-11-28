import 'dart:ui';

import 'package:final_proyect/core/settings/language_store.dart';
import 'package:final_proyect/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Must be overridden at startup with a loaded store.
final languageStoreProvider = Provider<LanguageStore>(
  (ref) => throw UnimplementedError('languageStoreProvider is not overridden'),
);

final localeControllerProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);

/// The language chosen in the app. Null means "follow the phone", which falls
/// back to English when the phone's language isn't supported.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() => _supported(ref.watch(languageStoreProvider).read());

  Future<void> select(Locale locale) async {
    final supported = _supported(locale.languageCode);
    if (supported == null) return;
    state = supported;
    try {
      await ref.read(languageStoreProvider).write(supported.languageCode);
    } on Exception {
      // The new language still applies now; it just won't be remembered.
      if (kDebugMode) debugPrint('Could not save the language choice.');
    }
  }

  static Locale? _supported(String? languageCode) {
    for (final locale in AppLocalizations.supportedLocales) {
      if (locale.languageCode == languageCode) return locale;
    }
    return null;
  }
}
