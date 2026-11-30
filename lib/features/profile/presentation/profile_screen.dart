import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/language_switch.dart';
import 'package:final_proyect/core/widgets/placeholder_view.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/features/auth/presentation/widgets/account_section.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder. Phase 10 adds stats and account actions.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: ScreenBody(
        children: [
          PlaceholderView(
            title: l10n.profileTitle,
            message: l10n.profilePlaceholder,
            icon: Icons.person_outline,
          ),
          const SizedBox(height: AppSpacing.xxl),
          // The switch already announces this label to screen readers.
          ExcludeSemantics(
            child: Text(
              l10n.languageLabel,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const LanguageSwitch(),
          const SizedBox(height: AppSpacing.xl),
          const AccountSection(),
          const SizedBox(height: AppSpacing.lg),
          TextButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: l10n.appName,
              applicationLegalese: l10n.creditsPiano,
              // Above the bottom navigation, with its own back button.
              useRootNavigator: true,
            ),
            child: Text(l10n.creditsButton),
          ),
          if (kDebugMode) ...[
            TextButton(
              onPressed: () => context.push(Routes.componentGallery),
              child: Text(l10n.galleryTitle),
            ),
            TextButton(
              onPressed: () => context.push(Routes.musicDemo),
              child: Text(l10n.musicDemoTitle),
            ),
          ],
        ],
      ),
    );
  }
}
