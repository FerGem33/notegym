import 'package:final_proyect/app/theme/app_theme.dart';
import 'package:final_proyect/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// A single widget with the app's theme and languages.
Widget localizedHost(Widget child, {String language = 'en'}) => MaterialApp(
  theme: AppTheme.dark(),
  locale: Locale(language),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  home: Scaffold(body: child),
);
