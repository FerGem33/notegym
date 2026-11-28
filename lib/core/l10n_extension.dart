import 'package:final_proyect/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

extension LocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
