import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/language_switch.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/core/widgets/section_title.dart';
import 'package:final_proyect/features/auth/presentation/auth_messages.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/auth/presentation/widgets/auth_banner.dart';
import 'package:final_proyect/features/profile/presentation/widgets/account_card.dart';
import 'package:final_proyect/features/profile/presentation/widgets/lesson_progress_card.dart';
import 'package:final_proyect/features/profile/presentation/widgets/stats_section.dart';
import 'package:final_proyect/features/progress/presentation/progress_providers.dart';
import 'package:final_proyect/features/progress/presentation/progress_summary_card.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The Profile tab: progress, stats, language and account actions.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final user = ref.watch(userProgressProvider).value;
    final logOut = ref.watch(authFormProvider(AuthForm.logOut));
    const gap = SizedBox(height: AppSpacing.md);
    const sectionGap = SizedBox(height: AppSpacing.xl);

    return Scaffold(
      body: ScreenBody(
        children: [
          Text(l10n.profileTitle, style: textTheme.headlineSmall),
          sectionGap,
          const AccountCard(),
          gap,
          // Also shows loading, error and missing progress, with retry.
          const ProgressSummaryCard(),
          sectionGap,
          if (user != null) ...[LessonProgressCard(user: user), sectionGap],
          const StatsSection(),
          sectionGap,
          // The switch already announces this label to screen readers.
          ExcludeSemantics(
            child: Text(l10n.languageLabel, style: textTheme.titleMedium),
          ),
          gap,
          const LanguageSwitch(),
          sectionGap,
          SectionTitle(l10n.accountTitle),
          gap,
          if (logOut.failure case final failure?) ...[
            AuthBanner.error(l10n.authFailureMessage(failure)),
            gap,
          ],
          PrimaryButton(
            label: l10n.logOut,
            isLoading: logOut.isSubmitting,
            onPressed: () =>
                ref.read(authFormProvider(AuthForm.logOut).notifier).signOut(),
          ),
          gap,
          TextButton.icon(
            onPressed: () => context.push(Routes.deleteAccount),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            icon: const Icon(Icons.delete_forever_outlined),
            label: Text(l10n.deleteAccount),
          ),
          sectionGap,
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
          if (kDebugMode)
            TextButton(
              onPressed: () => context.push(Routes.componentGallery),
              child: Text(l10n.galleryTitle),
            ),
        ],
      ),
    );
  }
}
