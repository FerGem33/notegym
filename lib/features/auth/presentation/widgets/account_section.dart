import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/widgets/primary_button.dart';
import 'package:final_proyect/features/auth/presentation/auth_messages.dart';
import 'package:final_proyect/features/auth/presentation/auth_providers.dart';
import 'package:final_proyect/features/auth/presentation/widgets/auth_banner.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Who is signed in, with a log out button. Temporary: Phase 10 builds the
/// profile screen.
class AccountSection extends ConsumerWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final user = ref.watch(sessionProvider).value;
    final form = ref.watch(authFormProvider(AuthForm.logOut));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (user != null) ...[
              Text(
                user.displayName ?? l10n.accountNoName,
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              if (user.email case final email?)
                Text(
                  email,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: AppSpacing.lg),
            ],
            if (form.failure case final failure?) ...[
              AuthBanner.error(l10n.authFailureMessage(failure)),
              const SizedBox(height: AppSpacing.lg),
            ],
            PrimaryButton(
              label: l10n.logOut,
              isLoading: form.isSubmitting,
              onPressed: () => ref
                  .read(authFormProvider(AuthForm.logOut).notifier)
                  .signOut(),
            ),
          ],
        ),
      ),
    );
  }
}
