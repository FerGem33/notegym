import 'package:final_proyect/app/router.dart';
import 'package:final_proyect/app/theme/app_theme.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/settings/locale_controller.dart';
import 'package:final_proyect/features/profile/presentation/profile_providers.dart';
import 'package:final_proyect/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Keeps the profile sync running. Nothing on screen depends on it yet.
    ref.listen(profileSyncProvider, (_, _) {});

    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      // Screens without an app bar also need light status bar icons.
      builder: (context, child) =>
          AnnotatedRegion(value: AppTheme.systemOverlay, child: child!),
      locale: ref.watch(localeControllerProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      // Not AppLocalizations.localizationsDelegates: that list targets the
      // Material library inside Flutter, not material_ui.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
