import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/language_switch.dart';
import 'package:final_proyect/core/widgets/placeholder_view.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Placeholder. Phase 2 adds the form and authentication.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: ScreenBody(
        centered: true,
        children: [
          Text(
            l10n.appName,
            style: textTheme.displaySmall,
            textAlign: TextAlign.center,
          ),
          PlaceholderView(
            title: l10n.loginTitle,
            message: l10n.loginPlaceholder,
            icon: Icons.login,
          ),
          const SizedBox(height: AppSpacing.xxl),
          PrimaryButton(
            label: l10n.loginPreview,
            onPressed: () => context.go(Routes.learn),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.previewNote,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          TextButton(
            onPressed: () => context.go(Routes.register),
            child: Text(l10n.loginCreateAccount),
          ),
          const SizedBox(height: AppSpacing.xl),
          const LanguageSwitch(),
        ],
      ),
    );
  }
}
